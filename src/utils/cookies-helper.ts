import { FACULTIES, NEWS_FEEDS } from "@/config/faculties";
import CookieManager from '@preeternal/react-native-cookie-manager';
import AsyncStorage from '@react-native-async-storage/async-storage';

type CookieSelectionEntry ="essential" | "analytics" | "externalContent";
type CookieSelection = Array<CookieSelectionEntry>;

const COOKIES_KEY = "cookie_selection" as const;
const COOKIE_HEADER_NAME = "in2cookiemodal-selection" as const;

function encodeCookieSelection(cookieSelection: CookieSelection): string {
    const json = JSON.stringify(cookieSelection).slice(1, -1);
    return `[${encodeURIComponent(json)}]`;
}

async function saveCookieSelectionToStorage(cookieSelection: CookieSelection) {
    await AsyncStorage.setItem(COOKIES_KEY, JSON.stringify(cookieSelection));
}

async function loadCookieSelectionFromStorage(): Promise<CookieSelection> {
    const saved = await AsyncStorage.getItem(COOKIES_KEY);
    return saved ? JSON.parse(saved) : [];
}

async function saveCookieSelectionToCookieManager(cookieSelection: CookieSelection) {
    const value = encodeCookieSelection(cookieSelection);

    const promises = FACULTIES.map(faculty => NEWS_FEEDS[faculty])
        .filter(Boolean)
        .map(feed => CookieManager.set(feed, {
                name: COOKIE_HEADER_NAME,
                value,
                secure: true,
            })
        );

    await Promise.all(promises);
}

export async function saveCookieSelection(cookieSelection: CookieSelection) {
    await saveCookieSelectionToStorage(cookieSelection);
    await saveCookieSelectionToCookieManager(cookieSelection);
}