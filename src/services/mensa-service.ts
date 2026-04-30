// Mensa data via OpenMensa REST API
// Docs: https://openmensa.org/api/v2
// Canteen IDs: 195 = Seybothstr (lunch), 300 = Seybothstr (evening)

import AsyncStorage from '@react-native-async-storage/async-storage';
import { useCallback, useEffect, useRef, useState } from 'react';

export const MENSA_CANTEEN_IDS = {
  seyboth: 195,
  pruefening: 109,
} as const;

export type MensaLocation = keyof typeof MENSA_CANTEEN_IDS;

export interface MensaMeal {
  id: number;
  name: string;
  category: string;
  prices: {
    students: number | null;
    employees: number | null;
    others: number | null;
  };
  notes: string[];
}

export type MensaResult =
  | { type: 'meals'; meals: MensaMeal[]; date: string }
  | { type: 'closed'; date: string }
  | { type: 'error' };

const BASE = 'https://openmensa.org/api/v2';
const CACHE_TTL_MS = 5 * 60 * 1000;
const STORAGE_KEY_PREFIX = 'mensa_last_known_';

const LOG_PREFIX = '[Mensa]';
const DEBUG = __DEV__;
function log(...args: unknown[]) { if (DEBUG) console.log(LOG_PREFIX, ...args); }
function logError(...args: unknown[]) { console.error(LOG_PREFIX, ...args); }

const cache = new Map<string, { data: MensaResult; ts: number }>();

function todayISO(): string {
  return new Date().toISOString().split('T')[0];
}

async function fetchMeals(
  canteenId: number,
  date: string,
): Promise<MensaResult> {
  const cacheKey = `${canteenId}_${date}`;
  const cached = cache.get(cacheKey);
  if (cached && Date.now() - cached.ts < CACHE_TTL_MS) {
    log(`Cache hit: canteen ${canteenId} for ${date}`);
    return cached.data;
  }

  log(`Fetching meals: canteen ${canteenId} for ${date}`);
  const start = Date.now();

  try {
    // First check if the canteen is open
    const dayRes = await fetch(
      `${BASE}/canteens/${canteenId}/days/${date}`,
    );
    if (dayRes.ok) {
      const day = await dayRes.json();
      if (day.closed) {
        log(`Canteen ${canteenId} is closed on ${date}`);
        const result: MensaResult = { type: 'closed', date };
        cache.set(cacheKey, { data: result, ts: Date.now() });
        return result;
      }
    }

    const mealRes = await fetch(
      `${BASE}/canteens/${canteenId}/days/${date}/meals`,
    );
    if (!mealRes.ok) {
      throw new Error(`HTTP ${mealRes.status}`);
    }
    const raw: Array<{
      id: number;
      name: string;
      category: string;
      prices: { students: number | null; employees: number | null; others: number | null };
      notes: string[];
    }> = await mealRes.json();

    const meals: MensaMeal[] = raw.map((m) => ({
      id: m.id,
      name: m.name,
      category: m.category,
      prices: m.prices,
      notes: m.notes ?? [],
    }));

    const result: MensaResult = { type: 'meals', meals, date };
    cache.set(cacheKey, { data: result, ts: Date.now() });
    log(`Fetched ${meals.length} meals for canteen ${canteenId} (${Date.now() - start}ms)`);
    // Persist last-known for offline/error fallback
    await AsyncStorage.setItem(
      STORAGE_KEY_PREFIX + canteenId,
      JSON.stringify(result),
    );
    return result;
  } catch (e) {
    logError(`Fetch failed for canteen ${canteenId}:`, e);
    // Try last-known from AsyncStorage
    try {
      const stored = await AsyncStorage.getItem(STORAGE_KEY_PREFIX + canteenId);
      if (stored) {
        log(`Using cached AsyncStorage fallback for canteen ${canteenId}`);
        return JSON.parse(stored) as MensaResult;
      }
    } catch {}
    return { type: 'error' };
  }
}

export function useMensaData(location: MensaLocation = 'seyboth') {
  const canteenId = MENSA_CANTEEN_IDS[location];
  const [data, setData] = useState<MensaResult | null>(null);
  const [loading, setLoading] = useState(true);
  const mountedRef = useRef(true);

  const refresh = useCallback(async () => {
    if (!mountedRef.current) return;
    setLoading(true);
    const result = await fetchMeals(canteenId, todayISO());
    if (mountedRef.current) {
      setData(result);
      setLoading(false);
    }
  }, [canteenId]);

  useEffect(() => {
    mountedRef.current = true;
    refresh();
    return () => { mountedRef.current = false; };
  }, [refresh]);

  return { data, loading, refresh };
}
