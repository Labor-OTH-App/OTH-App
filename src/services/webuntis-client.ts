/* eslint-disable @typescript-eslint/no-explicit-any */
import {
  DEMO_SESSION_ID,
  handleDemoRpc as demoRpcHandler,
  isDemoLogin,
} from "./webuntis-demo";

const BASE_URL = "https://othr.webuntis.com";
const SCHOOL = "othr";
const CLIENT = "OTH-APP";
// Cookie the WebUntis website sets for the school: "_" + base64(SCHOOL)
const SCHOOL_COOKIE = 'schoolname="_b3Rocg=="';

// Client is now mostly pure; caching is handled by react-query.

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

async function fetchWithNetworkError(
  ...args: Parameters<typeof fetch>
): ReturnType<typeof fetch> {
  try {
    return await fetch(...args);
  } catch (error) {
    if (error instanceof TypeError) {
      throw new WebUntisNetworkError(error);
    }
    throw error;
  }
}

export class WebUntisNetworkError extends Error {
  constructor(cause: unknown) {
    super("WebUntis request failed because the network is unavailable.", {
      cause,
    });
    this.name = "WebUntisNetworkError";
  }
}

export class WebUntisHttpError extends Error {
  readonly status: number;

  constructor(status: number) {
    super(`HTTP error! status: ${status}`);
    this.status = status;
    this.name = "WebUntisHttpError";
  }
}

export class WebUntisSessionExpiredError extends Error {
  constructor() {
    super("Session expired. Please login again.");
    this.name = "WebUntisSessionExpiredError";
  }
}

export class WebUntisRpcError extends Error {
  readonly code: number;

  constructor(code: number, message: string) {
    super(message);
    this.code = code;
    this.name = "WebUntisRpcError";
  }
}

export type UntisSchoolYear = {
  id: number;
  name: string;
  startDate: number;
  endDate: number;
};

export type UntisDateRange = {
  start: number;
  end: number;
};

// Intersects a date range with each school year and returns the non-empty
// parts. Untis dates are YYYYMMDD numbers, so they compare correctly as numbers.
export function clampToSchoolYears(
  startDate: number,
  endDate: number,
  schoolYears: UntisSchoolYear[],
): UntisDateRange[] {
  return schoolYears
    .map((sy) => ({
      start: Math.max(startDate, sy.startDate),
      end: Math.min(endDate, sy.endDate),
    }))
    .filter(({ start, end }) => start <= end)
    .sort((a, b) => a.start - b.start);
}

export type UntisElement = {
  id: number;
  name: string;
  longName: string;
};

export type UntisElementPartial = Partial<UntisElement> & {
  id: UntisElement["id"];
};

export type UntisLesson = {
  id: number;
  date: number;
  startTime: number;
  endTime: number;
  kl: UntisElementPartial[];
  su: UntisElementPartial[];
  ro: UntisElementPartial[];
  te?: UntisElementPartial[];
  lsnumber?: number;
  type?: string;
};

type UntisWeeklyData = {
  elements?: { type: number; id: number; name?: string; longName?: string }[];
  elementPeriods?: Record<
    string,
    { id: number; elements?: { type: number; id: number; state?: string }[] }[]
  >;
};

export class WebUntisClient {
  private sessionId: string | null = null;
  private username: string = "";

  private onUnautenticated?: () => void;

  constructor(onUnautenticated?: () => void) {
    this.onUnautenticated = onUnautenticated;
  }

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

    const response = await fetchWithNetworkError(url, {
      method: "POST",
      headers: headers,
      body: JSON.stringify(payload),
    });

    const duration = Date.now() - startTime;

    if (!response.ok) {
      logError(
        `API error: ${method} - HTTP ${response.status} (${duration}ms)`,
      );
      throw new WebUntisHttpError(response.status);
    }

    const result = await response.json();

    if (result.error) {
      logWarn(
        `API error: ${method} - ${result.error.message} (code ${result.error.code}, ${duration}ms)`,
      );
      // Handle session expiry (error code -8520)
      if (result.error.code === -8520) {
        log("Session expired, clearing session ID");
        this.sessionId = null;
        if (this.onUnautenticated) {
          this.onUnautenticated();
        }
        throw new WebUntisSessionExpiredError();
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
      log("Demo mode activated");
      this.sessionId = DEMO_SESSION_ID;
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
      return this.sessionId as string;
    }
    throw new Error("No session ID returned");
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
    methods: string[],
    typeId: number,
  ): Promise<UntisElement[]> {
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
            return results;
          }
        } catch {
          // ignore and try next
        }
      }
    }
    return [];
  }

  async getClasses(): Promise<UntisElement[]> {
    return this.getElements(["getKlassen", "getClasses"], 1);
  }

  async getSchoolYears(): Promise<UntisSchoolYear[]> {
    const res = await this.rpcCall("getSchoolyears");
    return res.result || [];
  }

  async getRooms(): Promise<UntisElement[]> {
    return this.getElements(["getRooms", "getLocations"], 4);
  }

  private async fetchAllLessonsForDate(date: number): Promise<UntisLesson[]> {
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
      `Fetched ${allLessons.length} lessons for ${date} (${apiCalls} API calls, ${duration}ms)`,
    );
    return allLessons;
  }

  async getLessonsForClass(
    classId: number,
    date: number,
  ): Promise<UntisLesson[]> {
    const allLessons = await this.fetchAllLessonsForDate(date);
    return allLessons.filter((lesson) =>
      lesson.kl.some((kl) => kl.id === classId),
    );
  }

  // Get teachers per lesson id for a week (getTimetable returns none for students)
  async getWeeklyTeachers(
    classId: number,
    weekStart: string,
  ): Promise<Map<number, UntisElementPartial[]>> {
    const teachersByLesson = new Map<number, UntisElementPartial[]>();
    if (this.isDemoMode()) {
      return teachersByLesson;
    }

    const url = `${BASE_URL}/WebUntis/api/public/timetable/weekly/data?elementType=1&elementId=${classId}&date=${weekStart}&formatId=1`;
    const headers: Record<string, string> = { "User-Agent": CLIENT };
    if (this.sessionId) {
      headers.Cookie = `JSESSIONID=${this.sessionId}; ${SCHOOL_COOKIE}`;
    }

    const startTime = Date.now();
    log(`API call: weeklyTimetable ${weekStart}`);
    try {
      const response = await fetchWithNetworkError(url, { headers });
      if (!response.ok) {
        throw new WebUntisHttpError(response.status);
      }
      const json = await response.json();
      const data: UntisWeeklyData | undefined = json?.data?.result?.data;

      // Element type 2 = teacher
      const teachers = new Map<number, UntisElementPartial>();
      for (const element of data?.elements ?? []) {
        if (element.type === 2) {
          teachers.set(element.id, element);
        }
      }

      for (const period of Object.values(data?.elementPeriods ?? {}).flat()) {
        const periodTeachers = (period.elements ?? [])
          .filter((e) => e.type === 2 && e.state !== "ABSENT")
          .map((e) => teachers.get(e.id))
          .filter((t): t is UntisElementPartial => t !== undefined);
        teachersByLesson.set(period.id, periodTeachers);
      }

      const duration = Date.now() - startTime;
      log(
        `API success: weeklyTimetable - ${teachersByLesson.size} items (${duration}ms)`,
      );
    } catch (error) {
      logWarn(`API error: weeklyTimetable - ${error}`);
    }
    return teachersByLesson;
  }

  // Get timetable for a class over a date range.
  // WebUntis rejects ranges that reach outside a school year (e.g. a week
  // starting Monday when the semester begins on Thursday). In that case the
  // school years are loaded fresh and the range is fetched per school year.
  async getTimetable(
    classId: number,
    startDate: number,
    endDate: number,
  ): Promise<UntisLesson[]> {
    let rpcError: WebUntisRpcError;
    try {
      return await this.fetchTimetableRange(classId, startDate, endDate);
    } catch (e) {
      if (!(e instanceof WebUntisRpcError)) {
        throw e;
      }
      rpcError = e;
    }

    const schoolYears = await this.getSchoolYears();
    if (schoolYears.length === 0) {
      logWarn(`No school years available to clamp ${startDate}-${endDate}`);
      throw rpcError;
    }

    const ranges = clampToSchoolYears(startDate, endDate, schoolYears);
    if (ranges.length === 0) {
      log(`Skipping timetable ${startDate}-${endDate}: outside school years`);
      return [];
    }

    const [onlyRange] = ranges;
    if (
      ranges.length === 1 &&
      onlyRange?.start === startDate &&
      onlyRange.end === endDate
    ) {
      // Range lies within a school year, so the error is not caused by the range
      throw rpcError;
    }

    const clamped = ranges.map(({ start, end }) => `${start}-${end}`);
    log(`Clamped timetable ${startDate}-${endDate} to ${clamped.join(", ")}`);

    const results = await Promise.all(
      ranges.map(({ start, end }) =>
        this.fetchTimetableRange(classId, start, end),
      ),
    );
    return results.flat();
  }

  // Throws WebUntisRpcError if WebUntis rejects the request
  private async fetchTimetableRange(
    classId: number,
    startDate: number,
    endDate: number,
  ): Promise<UntisLesson[]> {
    // Fetch with extended options first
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

    if (res.error) {
      throw new WebUntisRpcError(res.error.code, res.error.message);
    }
    return res.result || [];
  }

  // Get occupied rooms from the lesson store (loads if needed)
  async getOccupiedRooms(
    date: number,
  ): Promise<Map<number, { startTime: number; endTime: number }[]>> {
    const occupiedRooms = new Map<
      number,
      { startTime: number; endTime: number }[]
    >();
    const allLessons = await this.fetchAllLessonsForDate(date);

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
}
