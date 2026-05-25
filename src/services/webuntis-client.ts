/* eslint-disable @typescript-eslint/no-explicit-any */
import { 
  DEMO_SESSION_ID, 
  handleDemoRpc as demoRpcHandler, 
  isDemoLogin 
} from './webuntis-demo';

const BASE_URL = "https://othr.webuntis.com";
const SCHOOL = "othr";
const CLIENT = "OTH-APP";

// Cache expiration time (30 minutes)
const CACHE_TTL_MS = 30 * 60 * 1000;

// Logging configuration
const LOG_PREFIX = "[WebUntis]";
const DEBUG = __DEV__; // Only log in development mode

function log(...args: unknown[]) {
  if (DEBUG) {
    console.log(LOG_PREFIX, ...args);
  }
}

function logWarn(...args: unknown[]) {
  if (DEBUG) {
    console.warn(LOG_PREFIX, ...args);
  }
}

function logError(...args: unknown[]) {
  console.error(LOG_PREFIX, ...args);
}

export type UntisLesson = {
  id: number;
  date: number;
  startTime: number;
  endTime: number;
  kl: { id: number; name?: string; longName?: string }[];
  su: { id: number; name?: string; longName?: string }[];
  ro: { id: number; name?: string; longName?: string }[];
  te: { id: number; name?: string; longName?: string }[];
  lsnumber?: number;
  type?: string;
};

export type UntisElement = {
  id: number;
  name: string;
  longName: string;
};

type CacheEntry<T> = {
  data: T;
  timestamp: number;
};

type MethodCache = {
  method: string;
  params: Record<string, unknown>;
};

export class WebUntisClient {
  private sessionId: string | null = null;
  private username: string = "";

  // Cache for metadata (classes, rooms)
  private elementCache: Map<string, CacheEntry<UntisElement[]>> = new Map();

  // Unified lesson store: all lessons indexed by date (YYYYMMDD)
  private lessonStore: Map<number, CacheEntry<UntisLesson[]>> = new Map();

  // Track in-flight requests to prevent duplicate fetches
  private pendingLoads: Map<number, Promise<void>> = new Map();

  // Remember which API method/params worked for each element type
  private workingMethods: Map<string, MethodCache> = new Map();

  private isDemoMode(): boolean {
    return this.sessionId === DEMO_SESSION_ID;
  }

  private handleDemoRpc(method: string, params: Record<string, unknown>): any {
    log(`Demo RPC: ${method}`);
    return demoRpcHandler(method, params);
  }

  private async rpcCall(
    method: string,
    params: Record<string, unknown> = {},
    skipParamLog = false,
  ): Promise<any> {
    if (this.isDemoMode()) {
      return this.handleDemoRpc(method, params);
    }
    const url = `${BASE_URL}/WebUntis/jsonrpc.do?school=${SCHOOL}`;
    const headers: Record<string, string> = {
      "Content-Type": "application/json",
      "User-Agent": CLIENT,
    };
    if (this.sessionId) {
      headers.Cookie = `JSESSIONID=${this.sessionId}`;
    }

    const payload = {
      id: method,
      method: method,
      params: params,
      jsonrpc: "2.0",
    };

    const startTime = Date.now();
    if (skipParamLog) {
      log(`API call: ${method}`);
    } else {
      log(`API call: ${method}`, Object.keys(params).length > 0 ? params : "");
    }

    const response = await fetch(url, {
      method: "POST",
      headers: headers,
      body: JSON.stringify(payload),
    });

    const duration = Date.now() - startTime;

    if (!response.ok) {
      logError(
        `API error: ${method} - HTTP ${response.status} (${duration}ms)`,
      );
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const result = await response.json();

    if (result.error) {
      logWarn(`API error: ${method} - ${result.error.message} (${duration}ms)`);
      // Handle session expiry (error code -8520)
      if (result.error.code === -8520) {
        log("Session expired, clearing session ID");
        this.sessionId = null;
        throw new Error("Session expired. Please login again.");
      }
    } else {
      const resultSize = Array.isArray(result.result)
        ? result.result.length
        : 1;
      log(`API success: ${method} - ${resultSize} items (${duration}ms)`);
    }

    return result;
  }

  async login(user: string, pass: string): Promise<string> {
    log(`Login attempt for user: ${user}`);
    this.username = user;

    // Demo mode for app reviewers (Google Play / App Store)
    if (isDemoLogin(user, pass)) {
      log('Demo mode activated');
      this.sessionId = DEMO_SESSION_ID;
      this.elementCache.clear();
      this.lessonStore.clear();
      this.pendingLoads.clear();
      return this.sessionId;
    }

    const result = await this.rpcCall(
      "authenticate",
      {
        user: user,
        password: pass,
        client: CLIENT,
      },
      true,
    ); // Skip param logging for auth

    if (result.error) {
      logError(`Login failed: ${result.error.message}`);
      throw new Error(`Auth failed: ${result.error.message}`);
    }

    if (result.result?.sessionId) {
      this.sessionId = result.result.sessionId;
      log(`Login successful, session established`);
      // Clear all caches on new login
      this.elementCache.clear();
      this.lessonStore.clear();
      this.pendingLoads.clear();
      return this.sessionId as string;
    }
    throw new Error("No session ID returned");
  }

  private isElementCacheValid(cacheKey: string): boolean {
    const entry = this.elementCache.get(cacheKey);
    if (!entry) {
      return false;
    }
    return Date.now() - entry.timestamp < CACHE_TTL_MS;
  }

  private isLessonCacheValid(date: number): boolean {
    const entry = this.lessonStore.get(date);
    if (!entry) {
      return false;
    }
    return Date.now() - entry.timestamp < CACHE_TTL_MS;
  }

  private parseResponse(data: any): any[] {
    if (Array.isArray(data)) {
      return data;
    }
    if (typeof data === "object") {
      for (const k of ["elements", "classes", "subjects", "courses", "data"]) {
        if (Array.isArray(data[k])) {
          return data[k];
        }
      }
      const values = Object.values(data);
      if (values.length > 0 && typeof values[0] === "object") {
        return values as any[];
      }
    }
    return [];
  }

  private extractElements(items: any[]): UntisElement[] {
    const seenIds = new Set<number>();
    const results: UntisElement[] = [];

    for (const item of items) {
      const iId = item.id || item.elementId;
      const iName = item.name || item.longName || item.text;

      if (iId && iName && !seenIds.has(iId)) {
        seenIds.add(iId);
        results.push({
          id: iId,
          name: iName,
          longName: item.longName || iName,
        });
      }
    }
    return results;
  }

  async getElements(
    cacheKey: string,
    methods: string[],
    typeId: number,
  ): Promise<UntisElement[]> {
    // Check cache first
    if (this.isElementCacheValid(cacheKey)) {
      const cached = this.elementCache.get(cacheKey)?.data ?? [];
      log(`Cache hit: ${cacheKey} (${cached.length} items)`);
      return cached;
    }
    log(`Cache miss: ${cacheKey}, fetching...`);

    // If we know a working method, try it first
    const knownMethod = this.workingMethods.get(cacheKey);
    if (knownMethod) {
      try {
        const res = await this.rpcCall(knownMethod.method, knownMethod.params);
        if (res?.result) {
          const items = this.parseResponse(res.result);
          const results = this.extractElements(items);
          if (results.length > 0) {
            this.elementCache.set(cacheKey, {
              data: results,
              timestamp: Date.now(),
            });
            return results;
          }
        }
      } catch {
        // Known method failed, clear it and try others
        this.workingMethods.delete(cacheKey);
      }
    }

    // Try methods in order of likelihood (most specific first)
    const paramsList = [{}, { elementType: typeId }];

    for (const method of methods) {
      for (const params of paramsList) {
        try {
          const res = await this.rpcCall(method, params);
          if (!res?.result) {
            continue;
          }

          const items = this.parseResponse(res.result);
          const results = this.extractElements(items);

          if (results.length > 0) {
            // Remember this working method for future calls
            this.workingMethods.set(cacheKey, { method, params });
            this.elementCache.set(cacheKey, {
              data: results,
              timestamp: Date.now(),
            });
            return results;
          }
        } catch {
          // ignore error and try next
        }
      }
    }
    return [];
  }

  async getClasses(): Promise<UntisElement[]> {
    return this.getElements("classes", ["getKlassen", "getClasses"], 1);
  }

  async getRooms(): Promise<UntisElement[]> {
    return this.getElements("rooms", ["getRooms", "getLocations"], 4);
  }

  // Load all lessons for a specific date into the store (fetches all class timetables)
  async loadLessonsForDate(date: number): Promise<void> {
    // Already cached and valid
    if (this.isLessonCacheValid(date)) {
      const cached = this.lessonStore.get(date)?.data ?? [];
      log(`Lesson cache hit: ${date} (${cached.length} lessons)`);
      return;
    }

    // Check if there's already a pending request for this date
    const pending = this.pendingLoads.get(date);
    if (pending) {
      log(`Lesson load already pending for ${date}, waiting...`);
      return pending;
    }

    log(`Lesson cache miss: ${date}, fetching all class timetables...`);
    // Start the fetch and track it
    const loadPromise = this.fetchAllLessonsForDate(date);
    this.pendingLoads.set(date, loadPromise);

    try {
      await loadPromise;
    } finally {
      this.pendingLoads.delete(date);
    }
  }

  private async fetchAllLessonsForDate(date: number): Promise<void> {
    const startTime = Date.now();
    const classes = await this.getClasses();
    const allLessons: UntisLesson[] = [];
    const seenIds = new Set<number>();
    const BATCH_SIZE = 15;
    let apiCalls = 0;

    log(
      `Fetching timetables for ${classes.length} classes (batch size: ${BATCH_SIZE})`,
    );

    for (let i = 0; i < classes.length; i += BATCH_SIZE) {
      const batch = classes.slice(i, i + BATCH_SIZE);
      const batchNum = Math.floor(i / BATCH_SIZE) + 1;
      const totalBatches = Math.ceil(classes.length / BATCH_SIZE);
      log(`Processing batch ${batchNum}/${totalBatches}`);

      const results = await Promise.all(
        batch.map(async (cls) => {
          try {
            apiCalls++;
            const res = await this.rpcCall("getTimetable", {
              id: cls.id,
              type: 1,
              startDate: date,
              endDate: date,
            });
            return res?.result || [];
          } catch {
            return [];
          }
        }),
      );

      // Deduplicate lessons by ID and add to store
      for (const lessons of results) {
        for (const lesson of lessons) {
          if (lesson.id && !seenIds.has(lesson.id)) {
            seenIds.add(lesson.id);
            allLessons.push(lesson);
          }
        }
      }
    }

    const duration = Date.now() - startTime;
    log(
      `Loaded ${allLessons.length} lessons for ${date} (${apiCalls} API calls, ${duration}ms)`,
    );
    this.lessonStore.set(date, { data: allLessons, timestamp: Date.now() });
  }

  // Get lessons for a specific class from the store (loads if needed)
  async getLessonsForClass(
    classId: number,
    date: number,
  ): Promise<UntisLesson[]> {
    await this.loadLessonsForDate(date);
    const allLessons = this.lessonStore.get(date)?.data ?? [];
    return allLessons.filter((lesson) =>
      lesson.kl.some((kl) => kl.id === classId),
    );
  }

  // Get timetable for a class over a date range
  async getTimetable(
    classId: number,
    startDate: number,
    endDate: number,
  ): Promise<UntisLesson[]> {
    // For single-day requests, use the lesson store
    if (startDate === endDate) {
      return this.getLessonsForClass(classId, startDate);
    }

    // For multi-day requests, fetch directly with extended options
    try {
      const res = await this.rpcCall("getTimetable", {
        options: {
          element: {
            id: classId,
            type: 1,
          },
          startDate: startDate,
          endDate: endDate,
          showLsText: true,
          showStudentgroup: true,
          showLsNumber: true,
          showSubstText: true,
          showInfo: true,
          showBooking: true,
          klasseFields: ["id", "name", "longname"],
          roomFields: ["id", "name", "longname"],
          subjectFields: ["id", "name", "longname"],
          teacherFields: ["id", "name", "longname"],
        },
      });

      if (res.result) {
        return res.result;
      }
    } catch {
      console.log(
        "Extended timetable request failed, falling back to simple request",
      );
    }

    // Fallback to simple request
    const res = await this.rpcCall("getTimetable", {
      id: classId,
      type: 1,
      startDate: startDate,
      endDate: endDate,
    });

    return res.result || [];
  }

  // Get occupied rooms from the lesson store (loads if needed)
  async getOccupiedRooms(
    date: number,
  ): Promise<Map<number, { startTime: number; endTime: number }[]>> {
    await this.loadLessonsForDate(date);

    const occupiedRooms = new Map<
      number,
      { startTime: number; endTime: number }[]
    >();
    const allLessons = this.lessonStore.get(date)?.data ?? [];

    for (const lesson of allLessons) {
      const rooms = lesson.ro;
      for (const room of rooms) {
        const roomId = typeof room === "number" ? room : room.id;
        if (!roomId) {
          continue;
        }

        if (!occupiedRooms.has(roomId)) {
          occupiedRooms.set(roomId, []);
        }
        occupiedRooms.get(roomId)?.push({
          startTime: lesson.startTime,
          endTime: lesson.endTime,
        });
      }
    }

    return occupiedRooms;
  }

  // Find free rooms for a given time slot (uses lesson store)
  async findFreeRooms(
    date: number,
    startTime: number,
    endTime: number,
  ): Promise<UntisElement[]> {
    log(`Finding free rooms for ${date} ${startTime}-${endTime}`);
    const fetchStart = Date.now();

    const [allRooms, occupiedRooms] = await Promise.all([
      this.getRooms(),
      this.getOccupiedRooms(date),
    ]);

    const freeRooms = allRooms.filter((room) => {
      const occupiedSlots = occupiedRooms.get(room.id) ?? [];
      const hasConflict = occupiedSlots.some(
        (slot) => !(slot.endTime <= startTime || slot.startTime >= endTime),
      );
      return !hasConflict;
    });

    const duration = Date.now() - fetchStart;
    log(
      `Found ${freeRooms.length}/${allRooms.length} free rooms (${duration}ms)`,
    );
    return freeRooms;
  }

  // Get cache statistics for debugging
  getCacheStats(): { elements: number; lessons: number; pending: number } {
    return {
      elements: this.elementCache.size,
      lessons: this.lessonStore.size,
      pending: this.pendingLoads.size,
    };
  }
}
