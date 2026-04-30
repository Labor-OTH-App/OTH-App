// Bus departure data via EFA (Elektronische Fahrplanauskunft) JSON API
// Endpoint: https://efa.rvv.de/efa/XML_DM_REQUEST
// Stop ID 4014025 = OTH Regensburg (Seybothstraße)
// Response encoding: UTF-8

import AsyncStorage from '@react-native-async-storage/async-storage';
import { useCallback, useEffect, useRef, useState } from 'react';

// TechCampus/OTH
export const OTH_STOP_ID = '4014030'; // Note: 4014025 (Seybothstraße)

export interface Departure {
  line: string;
  direction: string;
  countdown: number; // minutes
  plannedTime: string; // "HH:MM"
  realTime: string | null; // "HH:MM" or null if no realtime
  delay: number; // minutes, 0 = on time
  platform: string | null;
}

export type BusResult =
  | { type: 'departures'; departures: Departure[] }
  | { type: 'error' };

const EFA_URL = 'https://efa.rvv.de/efa/XML_DM_REQUEST';
const CACHE_TTL_MS = 60 * 1000; // 1 minute
const STORAGE_KEY = 'bus_last_known';

const LOG_PREFIX = '[Bus]';
const DEBUG = __DEV__;
function log(...args: unknown[]) { if (DEBUG) console.log(LOG_PREFIX, ...args); }
function logError(...args: unknown[]) { console.error(LOG_PREFIX, ...args); }

let cache: { data: BusResult; ts: number } | null = null;

async function fetchDepartures(): Promise<BusResult> {
  if (cache && Date.now() - cache.ts < CACHE_TTL_MS) {
    log(`Cache hit: stop ${OTH_STOP_ID}`);
    return cache.data;
  }

  log(`Fetching departures for stop ${OTH_STOP_ID}`);
  const start = Date.now();

  try {
    const params = new URLSearchParams({
      outputFormat: 'JSON',
      coordOutputFormat: 'WGS84',
      name_dm: OTH_STOP_ID,
      type_dm: 'stopID',
      useRealtime: '1',
      mode: 'direct',
      dmLineSelection: 'ALLLINES',
      limit: '8',
    });

    const res = await fetch(`${EFA_URL}?${params}`, {
      headers: { Accept: '*/*' },
    });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);

    const text = await res.text();
    const json = JSON.parse(text);

    const raw: Array<{
      stopName?: string;
      countdown?: string | number;
      dateTime?: { hour?: string; minute?: string };
      realDateTime?: { hour?: string; minute?: string };
      servingLine?: { number?: string; direction?: string; delay?: string };
      platform?: string;
    }> = json?.departureList ?? [];

    const departures: Departure[] = raw.slice(0, 6).map((d) => {
      const planned = d.dateTime
        ? `${String(d.dateTime.hour ?? '').padStart(2, '0')}:${String(d.dateTime.minute ?? '').padStart(2, '0')}`
        : '--:--';
      const real = d.realDateTime
        ? `${String(d.realDateTime.hour ?? '').padStart(2, '0')}:${String(d.realDateTime.minute ?? '').padStart(2, '0')}`
        : null;
      const delay = parseInt(String(d.servingLine?.delay ?? '0'), 10) || 0;
      return {
        line: d.servingLine?.number ?? '?',
        direction: d.servingLine?.direction ?? '',
        countdown: parseInt(String(d.countdown ?? '0'), 10) || 0,
        plannedTime: planned,
        realTime: real,
        delay,
        platform: d.platform ?? null,
      };
    });

    const result: BusResult = { type: 'departures', departures };
    cache = { data: result, ts: Date.now() };
    log(`Fetched ${departures.length} departures (${Date.now() - start}ms)`);
    await AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(result));
    return result;
  } catch (e) {
    logError('Fetch failed:', e);
    try {
      const stored = await AsyncStorage.getItem(STORAGE_KEY);
      if (stored) {
        log('Using cached AsyncStorage fallback');
        return JSON.parse(stored) as BusResult;
      }
    } catch {}
    return { type: 'error' };
  }
}

export function useBusData() {
  const [data, setData] = useState<BusResult | null>(null);
  const [loading, setLoading] = useState(true);
  const mountedRef = useRef(true);

  const refresh = useCallback(async () => {
    if (!mountedRef.current) return;
    setLoading(true);
    const result = await fetchDepartures();
    if (mountedRef.current) {
      setData(result);
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    mountedRef.current = true;
    refresh();
    return () => { mountedRef.current = false; };
  }, [refresh]);

  // Re-fetch every 60 s so countdown values stay current
  useEffect(() => {
    const id = setInterval(() => {
      if (mountedRef.current) refresh();
    }, 60_000);
    return () => clearInterval(id);
  }, [refresh]);

  return { data, loading, refresh };
}
