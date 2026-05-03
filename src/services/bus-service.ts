// Bus departure data via EFA (Elektronische Fahrplanauskunft) JSON API
// Endpoint: https://efa.rvv.de/efa/XML_DM_REQUEST
// Stop ID 4014025 = OTH Regensburg (Seybothstraße)
// Response encoding: UTF-8

import { useQuery } from '@tanstack/react-query';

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
const STALE_TIME_MS = 60 * 1000; // 1 minute
const REFETCH_INTERVAL_MS = 60 * 1000; // re-fetch every 60s so countdowns stay current

const LOG_PREFIX = '[Bus]';
const DEBUG = __DEV__;
function log(...args: unknown[]) { if (DEBUG) console.log(LOG_PREFIX, ...args); }
function logError(...args: unknown[]) { console.error(LOG_PREFIX, ...args); }

async function fetchDepartures(): Promise<Exclude<BusResult, { type: 'error' }>> {
  log(`Fetching departures for stop ${OTH_STOP_ID}`);
  const start = Date.now();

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

  log(`Fetched ${departures.length} departures (${Date.now() - start}ms)`);
  return { type: 'departures', departures };
}

export function useBusData() {
  const { data, isLoading, isError, refetch } = useQuery({
    queryKey: ['bus', OTH_STOP_ID],
    queryFn: fetchDepartures,
    staleTime: STALE_TIME_MS,
    refetchInterval: REFETCH_INTERVAL_MS,
  });

  if (isError) logError('Query error');

  return {
    data: isError ? ({ type: 'error' } as BusResult) : (data ?? null),
    loading: isLoading,
    refresh: refetch,
  };
}
