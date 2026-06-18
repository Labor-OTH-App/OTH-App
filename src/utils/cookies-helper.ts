import { FACULTIES, NEWS_FEEDS } from "@/config/faculties";
import CookieManager from "@preeternal/react-native-cookie-manager";
import AsyncStorage from "@react-native-async-storage/async-storage";

export type CookieSelectionEntry =
  | "essential"
  | "analytics"
  | "externalContent";

export type CookieSelection = Readonly<Record<CookieSelectionEntry, boolean>>;

export const DEFAULT_COOKIE_SELECTION: CookieSelection = {
  essential: false,
  analytics: false,
  externalContent: false,
};

const COOKIES_KEY = "cookie_selection" as const;
const COOKIE_HEADER_NAME = "in2cookiemodal-selection" as const;

function serializeCookieSelection(selection: CookieSelection): string {
  // Stored as an array of enabled entries for backward compatibility.
  const enabled = (Object.keys(selection) as CookieSelectionEntry[]).filter(
    (k) => selection[k],
  );
  return JSON.stringify(enabled);
}

function deserializeCookieSelection(serialized: string): CookieSelection {
  const entries = JSON.parse(serialized) as CookieSelectionEntry[];
  const result: Record<CookieSelectionEntry, boolean> = {
    ...DEFAULT_COOKIE_SELECTION,
  };
  for (const entry of entries) {
    result[entry] = true;
  }
  return result;
}

function encodeCookieSelection(selection: CookieSelection): string {
  const enabled = (Object.keys(selection) as CookieSelectionEntry[]).filter(
    (k) => selection[k],
  );
  const json = JSON.stringify(enabled).slice(1, -1);
  return `[${encodeURIComponent(json)}]`;
}

async function saveCookieSelectionToStorage(selection: CookieSelection) {
  await AsyncStorage.setItem(COOKIES_KEY, serializeCookieSelection(selection));
}

export async function loadCookieSelection(): Promise<CookieSelection> {
  const saved = await AsyncStorage.getItem(COOKIES_KEY);
  if (!saved) {
    return DEFAULT_COOKIE_SELECTION;
  }
  return deserializeCookieSelection(saved);
}

async function saveCookieSelectionToCookieManager(selection: CookieSelection) {
  const value = encodeCookieSelection(selection);

  const promises = FACULTIES.map((faculty) => NEWS_FEEDS[faculty])
    .filter((feed): feed is string => Boolean(feed))
    .map((feed) =>
      CookieManager.set(feed, {
        name: COOKIE_HEADER_NAME,
        value,
        secure: true,
      }),
    );

  await Promise.all(promises);
}

export async function saveCookieSelection(selection: CookieSelection) {
  await Promise.all([
    saveCookieSelectionToStorage(selection),
    saveCookieSelectionToCookieManager(selection),
  ]);
}

export async function applyStoredCookieSelection() {
  const selection = await loadCookieSelection();
  await saveCookieSelectionToCookieManager(selection);
  return true;
}
