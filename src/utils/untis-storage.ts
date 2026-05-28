import AsyncStorage from "@react-native-async-storage/async-storage";
import * as SecureStore from "expo-secure-store";

// Storage keys
const CREDENTIALS_KEY = "webuntis_credentials";
const COURSE_PREFS_KEY = "webuntis_course_prefs";
const STARRED_COURSES_KEY = "webuntis_starred_courses";

export type StoredCredentials = {
  username: string;
  password: string;
};

export type StoredCoursePrefs =
  | {
      classId: string;
      courseName: string;
    }
  | { pcid: string };

export async function deleteAllUntisData() {
  try {
    await Promise.all([
      SecureStore.deleteItemAsync(CREDENTIALS_KEY),
      AsyncStorage.removeItem(COURSE_PREFS_KEY),
    ]);
  } catch (e) {
    console.error("Failed to delete WebUntis data:", e);
    throw e;
  }
}

// Helper to check if credentials exist (used by settings)
export async function hasStoredCredentials(): Promise<{
  hasCredentials: boolean;
  username: string | null;
}> {
  try {
    const credentials = await SecureStore.getItemAsync(CREDENTIALS_KEY);

    let username = null;
    if (credentials) {
      const parsed = JSON.parse(credentials);
      username = parsed.username || null;
    }

    return { hasCredentials: !!credentials, username };
  } catch (e) {
    console.error("Failed to check credentials:", e);
    return { hasCredentials: false, username: null };
  }
}

// Credentials (secure storage)
export async function loadCredentials(): Promise<StoredCredentials | null> {
  try {
    const saved = await SecureStore.getItemAsync(CREDENTIALS_KEY);
    return saved ? JSON.parse(saved) : null;
  } catch (e) {
    console.error("Failed to load credentials:", e);
    return null;
  }
}

export async function saveCredentials(
  username: string,
  password: string,
): Promise<void> {
  try {
    await SecureStore.setItemAsync(
      CREDENTIALS_KEY,
      JSON.stringify({ username, password }),
    );
  } catch (e) {
    console.error("Failed to save credentials:", e);
  }
}

export async function clearCredentials(): Promise<void> {
  try {
    await SecureStore.deleteItemAsync(CREDENTIALS_KEY);
  } catch (e) {
    console.error("Failed to clear credentials:", e);
  }
}

export const COURSE_PREFS_QUERY_KEY = "coursePrefs" as const;

// Course preferences (regular storage)
export async function loadCoursePrefs(): Promise<StoredCoursePrefs | null> {
  try {
    const saved = await AsyncStorage.getItem(COURSE_PREFS_KEY);
    return saved ? JSON.parse(saved) : null;
  } catch (e) {
    console.error("Failed to load course preferences:", e);
    return null;
  }
}

export async function saveCoursePrefs(prefs: StoredCoursePrefs): Promise<void> {
  try {
    await AsyncStorage.setItem(COURSE_PREFS_KEY, JSON.stringify(prefs));
  } catch (e) {
    console.error("Failed to save course preferences:", e);
  }
}

// Starred courses
export async function loadStarredCourses(): Promise<Set<number>> {
  try {
    const saved = await AsyncStorage.getItem(STARRED_COURSES_KEY);
    return saved ? new Set(JSON.parse(saved)) : new Set();
  } catch (e) {
    console.error("Failed to load starred courses:", e);
    return new Set();
  }
}

export async function saveStarredCourses(
  starredIds: Set<number>,
): Promise<void> {
  try {
    await AsyncStorage.setItem(
      STARRED_COURSES_KEY,
      JSON.stringify([...starredIds]),
    );
  } catch (e) {
    console.error("Failed to save starred courses:", e);
  }
}

// --- Personalized calendars (multiple, each tied to a base class) ---

const PERSONALIZED_LIST_KEY = "webuntis_personalized_calendars";

type Digit = 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9;
type HH = `${0 | 1}${Digit}` | `2${0 | 1 | 2 | 3}`;
type MM = `${0 | 1 | 2 | 3 | 4 | 5}${Digit}`;
type TimeString = `${HH}:${MM}`;

// One custom subject the user typed in (recurs inside its parent PC only).
export type CustomCourse = {
  id: string;
  title: string;
  location?: string;
  dayOfWeek: 1 | 2 | 3 | 4 | 5 | 6 | 7; // 1 = Monday ... 7 = Sunday
  startTime: TimeString; // "HH:MM"
  endTime: TimeString; // "HH:MM"
  color?: string;
  weekInterval?: number; // every N weeks, must be >= 1 (default 1 = every week)
  firstDate?: string; // ISO date of the first occurrence (used to phase the recurrence)
};

// One personalized calendar — many can coexist; each is a separate entry.
export type PersonalizedCalendar = {
  id: string; // stable unique id
  name: string;
  baseClassId: string; // the regular course it's based on
  baseClassName: string; // remembered for the picker label
  hiddenSubjectIds: number[];
  renames: Record<number, string>;
  customCourses: CustomCourse[];
};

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
function normalizePc(
  parsed: Partial<PersonalizedCalendar>,
): PersonalizedCalendar | null {
  if (!parsed.name || !parsed.baseClassId) {
    return null;
  }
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

// Loads all personalized calendars.
export async function loadPersonalizedList(): Promise<PersonalizedCalendar[]> {
  try {
    const saved = await AsyncStorage.getItem(PERSONALIZED_LIST_KEY);
    if (!saved) {
      return [];
    }
    const arr = JSON.parse(saved);
    if (!Array.isArray(arr)) {
      return [];
    }
    return arr
      .map((p) => normalizePc(p))
      .filter((p): p is PersonalizedCalendar => p !== null);
  } catch (e) {
    console.error("Failed to load personalized calendars:", e);
    return [];
  }
}

// Persists the full list of personalized calendars.
export async function savePersonalizedList(
  list: PersonalizedCalendar[],
): Promise<void> {
  try {
    await AsyncStorage.setItem(PERSONALIZED_LIST_KEY, JSON.stringify(list));
  } catch (e) {
    console.error("Failed to save personalized calendars:", e);
  }
}
