import { FACULTIES, NEWS_FEEDS } from "@/config/faculties";
import CookieManager from '@preeternal/react-native-cookie-manager';
import AsyncStorage from '@react-native-async-storage/async-storage';

export type CookieSelectionEntry = "essential" | "analytics" | "externalContent";
export type CreateCookieSelectionOptions = {[E in CookieSelectionEntry]: boolean};

const COOKIES_KEY = "cookie_selection" as const;
const COOKIE_HEADER_NAME = "in2cookiemodal-selection" as const;

export class CookieSelection extends Set<CookieSelectionEntry> {
    static fromOptions({ essential, analytics, externalContent }: CreateCookieSelectionOptions) {
        const selection = new CookieSelection();
        if(essential) selection.add("essential");
        if(analytics) selection.add("analytics");
        if(externalContent) selection.add("externalContent");
        return selection;
    }

    static deserialize(serialized: string) {
        return new CookieSelection(JSON.parse(serialized));
    }

    serialize() {
        return JSON.stringify([ ...this]);
    }
}


function encodeCookieSelection(cookieSelection: CookieSelection): string {
    const json = cookieSelection.serialize().slice(1, -1);
    return `[${encodeURIComponent(json)}]`;
}

async function saveCookieSelectionToStorage(cookieSelection: CookieSelection) {
    await AsyncStorage.setItem(COOKIES_KEY, cookieSelection.serialize());
}

async function loadCookieSelectionFromStorage(): Promise<CookieSelection> {
    const saved = await AsyncStorage.getItem(COOKIES_KEY);
    if(!saved) return new CookieSelection();
    return CookieSelection.deserialize(saved);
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
    await Promise.all([saveCookieSelectionToStorage(cookieSelection), saveCookieSelectionToCookieManager(cookieSelection)]);
}

// Load selection from AsyncStorage (returns empty selection when none stored)
export async function loadCookieSelection(): Promise<CookieSelection> {
    return loadCookieSelectionFromStorage();
}

// Apply stored selection to CookieManager (useful on app start or before opening webviews)
export async function applyStoredCookieSelection() {
    const selection = await loadCookieSelectionFromStorage();
    await saveCookieSelectionToCookieManager(selection);
    return true;
}