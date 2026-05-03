// Mensa data via OpenMensa REST API
// Docs: https://openmensa.org/api/v2
// Canteen IDs: 195 = Seybothstr (lunch), 300 = Seybothstr (evening)

import { useQuery } from '@tanstack/react-query';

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
const STALE_TIME_MS = 5 * 60 * 1000;

const LOG_PREFIX = '[Mensa]';
const DEBUG = __DEV__;
function log(...args: unknown[]) { if (DEBUG) console.log(LOG_PREFIX, ...args); }
function logError(...args: unknown[]) { console.error(LOG_PREFIX, ...args); }

function todayISO(): string {
  return new Date().toISOString().split('T')[0];
}

async function fetchMeals(
  canteenId: number,
  date: string,
): Promise<Exclude<MensaResult, { type: 'error' }>> {
  log(`Fetching meals: canteen ${canteenId} for ${date}`);
  const start = Date.now();

  // First check if the canteen is open
  const dayRes = await fetch(`${BASE}/canteens/${canteenId}/days/${date}`);
  if (dayRes.ok) {
    const day = await dayRes.json();
    if (day.closed) {
      log(`Canteen ${canteenId} is closed on ${date}`);
      return { type: 'closed', date };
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

  log(`Fetched ${meals.length} meals for canteen ${canteenId} (${Date.now() - start}ms)`);
  return { type: 'meals', meals, date };
}

export function useMensaData(location: MensaLocation = 'seyboth') {
  const canteenId = MENSA_CANTEEN_IDS[location];
  const date = todayISO();

  const { data, isLoading, isError, refetch } = useQuery({
    queryKey: ['mensa', canteenId, date],
    queryFn: () => fetchMeals(canteenId, date),
    staleTime: STALE_TIME_MS,
  });

  if (isError) logError(`Query error for canteen ${canteenId}`);

  return {
    data: isError ? ({ type: 'error' } as MensaResult) : (data ?? null),
    loading: isLoading,
    refresh: refetch,
  };
}
