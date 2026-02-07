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
