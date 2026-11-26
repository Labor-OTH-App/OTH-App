// Mensa data via OpenMensa REST API
// Docs: https://openmensa.org/api/v2
// Canteen IDs: 195 = Seybothstr (lunch), 300 = Seybothstr (evening)

import { useQuery } from "@tanstack/react-query";

export const MENSA_CANTEEN_IDS = {
  seyboth: 195,
  pruefening: 109,
} as const;

export type MensaLocation = keyof typeof MENSA_CANTEEN_IDS;

export type MensaMeal = {
  id: number;
  name: string;
  category: string;
  prices: {
    students: number | null;
    employees: number | null;
    others: number | null;
  };
  notes: string[];
};

export type MensaResult =
  | { type: "meals"; meals: MensaMeal[]; date: string }
  | { type: "closed"; date: string }
  | { type: "error" };

const BASE = "https://openmensa.org/api/v2";
const STALE_TIME_MS = 5 * 60 * 1000;

const LOG_PREFIX = "[Mensa]";
const DEBUG = __DEV__;
function log(...args: unknown[]) {
  if (DEBUG) {
    console.log(LOG_PREFIX, ...args);
  }
}
function logError(...args: unknown[]) {
  console.error(LOG_PREFIX, ...args);
}

function todayISO(): string {
  return new Date().toISOString().split("T")[0] ?? "";
}

function addDays(dateISO: string, days: number): string {
  const d = new Date(dateISO);
  d.setDate(d.getDate() + days);
  return d.toISOString().split("T")[0] ?? "";
}

async function fetchMealsForDate(
  canteenId: number,
  date: string,
): Promise<
  | { type: "meals"; meals: MensaMeal[]; date: string }
  | { type: "closed"; date: string }
> {
  const dayRes = await fetch(`${BASE}/canteens/${canteenId}/days/${date}`);
  if (dayRes.ok) {
    const day = await dayRes.json();
    if (day.closed) {
      log(`Canteen ${canteenId} closed on ${date}`);
      return { type: "closed", date };
    }
  }

  const mealRes = await fetch(
    `${BASE}/canteens/${canteenId}/days/${date}/meals`,
  );
  if (!mealRes.ok) {
    return { type: "closed", date };
  }
  const raw: {
    id: number;
    name: string;
    category: string;
    prices: {
      students: number | null;
      employees: number | null;
      others: number | null;
    };
    notes: string[] | null;
  }[] = await mealRes.json();

  if (!Array.isArray(raw) || raw.length === 0) {
    return { type: "closed", date };
  }

  const meals: MensaMeal[] = raw.map((m) => ({
    id: m.id,
    name: m.name,
    category: m.category,
    prices: m.prices,
    notes: m.notes ?? [],
  }));
  return { type: "meals", meals, date };
}

async function fetchMeals(
  canteenId: number,
  date: string,
): Promise<Exclude<MensaResult, { type: "error" }>> {
  log(`Fetching meals: canteen ${canteenId} from ${date}`);
  const start = Date.now();

  for (let i = 0; i < 7; i++) {
    const d = i === 0 ? date : addDays(date, i);
    const result = await fetchMealsForDate(canteenId, d);
    if (result.type === "meals") {
      log(`Found meals on ${d} (+${i}d, ${Date.now() - start}ms)`);
      return result;
    }
    log(`No meals on ${d}, trying next day...`);
  }

  log(`No meals found within 7 days of ${date}`);
  return { type: "closed", date };
}

export function useMensaData(location: MensaLocation = "seyboth") {
  const canteenId = MENSA_CANTEEN_IDS[location];
  const date = todayISO();

  const { data, isLoading, isError, refetch } = useQuery({
    queryKey: ["mensa", canteenId, date],
    queryFn: () => fetchMeals(canteenId, date),
    staleTime: STALE_TIME_MS,
  });

  if (isError) {
    logError(`Query error for canteen ${canteenId}`);
  }

  return {
    data: isError ? ({ type: "error" } as MensaResult) : (data ?? null),
    loading: isLoading,
    refresh: refetch,
  };
}
