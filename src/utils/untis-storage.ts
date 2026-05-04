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

// --- Personalized calendar (one per user, scoped to its own base class) ---

const PERSONALIZED_KEY = 'webuntis_personalized_calendar';

// One custom subject the user typed in (recurs weekly inside the PC only).
export interface CustomCourse {
    id: string;
    title: string;
    location?: string;
    dayOfWeek: number; // 1 = Monday ... 7 = Sunday
    startTime: string; // "HH:MM"
    endTime: string;   // "HH:MM"
    color?: string;
}

// The user's single personalized calendar — null if they haven't created one.
export interface PersonalizedCalendar {
    name: string;
    baseClassId: string;        // the regular course it's based on
    baseClassName: string;      // remembered for the picker label
    hiddenSubjectIds: number[];
    renames: { [subjectId: number]: string };
    customCourses: CustomCourse[];
}

// Builds an empty personalized calendar with the given name and base class.
export function makePersonalized(
    name: string,
    baseClassId: string,
    baseClassName: string,
): PersonalizedCalendar {
    return {
        name,
        baseClassId,
        baseClassName,
        hiddenSubjectIds: [],
        renames: {},
        customCourses: [],
    };
}

// Loads the saved personalized calendar, or null if none exists.
export async function loadPersonalized(): Promise<PersonalizedCalendar | null> {
    try {
        const saved = await AsyncStorage.getItem(PERSONALIZED_KEY);
        if (!saved) return null;
        const parsed = JSON.parse(saved) as Partial<PersonalizedCalendar>;
        if (!parsed.name || !parsed.baseClassId) return null;
        return {
            name: parsed.name,
            baseClassId: parsed.baseClassId,
            baseClassName: parsed.baseClassName ?? "",
            hiddenSubjectIds: parsed.hiddenSubjectIds ?? [],
            renames: parsed.renames ?? {},
            customCourses: parsed.customCourses ?? [],
        };
    } catch (e) {
        console.error('Failed to load personalized calendar:', e);
        return null;
    }
}

// Persists the personalized calendar (creates or updates).
export async function savePersonalized(pc: PersonalizedCalendar): Promise<void> {
    try {
        await AsyncStorage.setItem(PERSONALIZED_KEY, JSON.stringify(pc));
    } catch (e) {
        console.error('Failed to save personalized calendar:', e);
    }
}

// Wipes hides, renames and custom courses but keeps the calendar's name and base class.
export async function resetPersonalized(): Promise<PersonalizedCalendar | null> {
    const current = await loadPersonalized();
    if (!current) return null;
    const fresh: PersonalizedCalendar = {
        ...current,
        hiddenSubjectIds: [],
        renames: {},
        customCourses: [],
    };
    await savePersonalized(fresh);
    return fresh;
}

// Removes the personalized calendar entirely.
export async function deletePersonalized(): Promise<void> {
    try {
        await AsyncStorage.removeItem(PERSONALIZED_KEY);
    } catch (e) {
        console.error('Failed to delete personalized calendar:', e);
    }
}
