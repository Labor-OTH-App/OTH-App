import AsyncStorage from '@react-native-async-storage/async-storage';
import * as SecureStore from 'expo-secure-store';

// Storage keys
const CREDENTIALS_KEY = 'webuntis_credentials';
const COURSE_PREFS_KEY = 'webuntis_course_prefs';
const STARRED_COURSES_KEY = 'webuntis_starred_courses';

export interface StoredCredentials {
    username: string;
    password: string;
}

export interface StoredCoursePrefs {
    classId: string;
    courseName: string;
}

// Credentials (secure storage)
export async function loadCredentials(): Promise<StoredCredentials | null> {
    try {
        const saved = await SecureStore.getItemAsync(CREDENTIALS_KEY);
        return saved ? JSON.parse(saved) : null;
    } catch (e) {
        console.error('Failed to load credentials:', e);
        return null;
    }
}

export async function saveCredentials(username: string, password: string): Promise<void> {
    try {
        await SecureStore.setItemAsync(CREDENTIALS_KEY, JSON.stringify({ username, password }));
    } catch (e) {
        console.error('Failed to save credentials:', e);
    }
}

export async function clearCredentials(): Promise<void> {
    try {
        await SecureStore.deleteItemAsync(CREDENTIALS_KEY);
    } catch (e) {
        console.error('Failed to clear credentials:', e);
    }
}

// Course preferences (regular storage)
export async function loadCoursePrefs(): Promise<StoredCoursePrefs | null> {
    try {
        const saved = await AsyncStorage.getItem(COURSE_PREFS_KEY);
        return saved ? JSON.parse(saved) : null;
    } catch (e) {
        console.error('Failed to load course preferences:', e);
        return null;
    }
}

export async function saveCoursePrefs(classId: string, courseName: string): Promise<void> {
    try {
        await AsyncStorage.setItem(COURSE_PREFS_KEY, JSON.stringify({ classId, courseName }));
    } catch (e) {
        console.error('Failed to save course preferences:', e);
    }
}

// Starred courses
export async function loadStarredCourses(): Promise<Set<number>> {
    try {
        const saved = await AsyncStorage.getItem(STARRED_COURSES_KEY);
        return saved ? new Set(JSON.parse(saved)) : new Set();
    } catch (e) {
        console.error('Failed to load starred courses:', e);
        return new Set();
    }
}

export async function saveStarredCourses(starredIds: Set<number>): Promise<void> {
    try {
        await AsyncStorage.setItem(STARRED_COURSES_KEY, JSON.stringify([...starredIds]));
    } catch (e) {
        console.error('Failed to save starred courses:', e);
    }
}

// --- Personalized calendars (multiple, each tied to a base class) ---

const PERSONALIZED_LIST_KEY = 'webuntis_personalized_calendars';
const LEGACY_PERSONALIZED_KEY = 'webuntis_personalized_calendar';

// One custom subject the user typed in (recurs inside its parent PC only).
export interface CustomCourse {
    id: string;
    title: string;
    location?: string;
    dayOfWeek: number;   // 1 = Monday ... 7 = Sunday
    startTime: string;   // "HH:MM"
    endTime: string;     // "HH:MM"
    color?: string;
    weekInterval?: number; // 1 = weekly, 2 = biweekly, 3 = every 3 weeks
    firstDate?: string;    // ISO date of the first occurrence (used to phase the recurrence)
}

// One personalized calendar — many can coexist; each is a separate entry.
export interface PersonalizedCalendar {
    id: string;                 // stable unique id
    name: string;
    baseClassId: string;        // the regular course it's based on
    baseClassName: string;      // remembered for the picker label
    hiddenSubjectIds: number[];
    renames: { [subjectId: number]: string };
    customCourses: CustomCourse[];
}

// Generates a stable unique id for a personalized calendar entry.
function makePcId(): string {
    return `pc-${Date.now()}-${Math.floor(Math.random() * 10000)}`;
}

// Builds an empty personalized calendar with the given name and base class.
export function makePersonalized(
    name: string,
    baseClassId: string,
    baseClassName: string,
): PersonalizedCalendar {
    return {
        id: makePcId(),
        name,
        baseClassId,
        baseClassName,
        hiddenSubjectIds: [],
        renames: {},
        customCourses: [],
    };
}

// Normalises one parsed PC entry from storage (fills missing fields with safe defaults).
function normalizePc(parsed: Partial<PersonalizedCalendar>): PersonalizedCalendar | null {
    if (!parsed.name || !parsed.baseClassId) return null;
    return {
        id: parsed.id ?? makePcId(),
        name: parsed.name,
        baseClassId: parsed.baseClassId,
        baseClassName: parsed.baseClassName ?? "",
        hiddenSubjectIds: parsed.hiddenSubjectIds ?? [],
        renames: parsed.renames ?? {},
        customCourses: parsed.customCourses ?? [],
    };
}

// One-time migration: if the legacy single-PC entry exists, convert it into the list format.
async function migrateLegacyPersonalized(): Promise<void> {
    try {
        const legacy = await AsyncStorage.getItem(LEGACY_PERSONALIZED_KEY);
        if (!legacy) return;
        const parsed = normalizePc(JSON.parse(legacy));
        if (parsed) {
            await AsyncStorage.setItem(
                PERSONALIZED_LIST_KEY,
                JSON.stringify([parsed]),
            );
        }
        await AsyncStorage.removeItem(LEGACY_PERSONALIZED_KEY);
    } catch (e) {
        console.error('Failed to migrate legacy personalized calendar:', e);
    }
}

// Loads all personalized calendars (running the legacy migration on first load).
export async function loadPersonalizedList(): Promise<PersonalizedCalendar[]> {
    try {
        await migrateLegacyPersonalized();
        const saved = await AsyncStorage.getItem(PERSONALIZED_LIST_KEY);
        if (!saved) return [];
        const arr = JSON.parse(saved);
        if (!Array.isArray(arr)) return [];
        return arr
            .map((p) => normalizePc(p))
            .filter((p): p is PersonalizedCalendar => p !== null);
    } catch (e) {
        console.error('Failed to load personalized calendars:', e);
        return [];
    }
}

// Persists the full list of personalized calendars.
export async function savePersonalizedList(list: PersonalizedCalendar[]): Promise<void> {
    try {
        await AsyncStorage.setItem(PERSONALIZED_LIST_KEY, JSON.stringify(list));
    } catch (e) {
        console.error('Failed to save personalized calendars:', e);
    }
}
