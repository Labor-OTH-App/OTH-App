// Client for the public WebUntis REST API used by the WebUntis website.
// Caching is handled by react-query.

const API_URL =
  "https://othr.webuntis.com/WebUntis/api/public/timetable/weekly";
const CLIENT = "OTH-APP";
// Cookie the WebUntis website sets for the school: "_" + base64("othr")
const SCHOOL_COOKIE = 'schoolname="_b3Rocg=="';

// Logging configuration
const LOG_PREFIX = "[WebUntis]";
const DEBUG = __DEV__; // Only log in development mode

function log(...args: unknown[]) {
  if (DEBUG) {
    console.log(LOG_PREFIX, ...args);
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

// Thrown when the OTH has disabled anonymous access to public timetables
export class WebUntisPublicAccessError extends Error {
  constructor() {
    super("WebUntis timetables are not publicly available.");
    this.name = "WebUntisPublicAccessError";
  }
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

export enum UntisElementType {
  Class = 1,
  Teacher = 2,
  Subject = 3,
  Room = 4,
}

type PageConfigResponse = {
  data?: {
    elements?: { id: number; name?: string; longName?: string }[];
  };
};

type WeeklyElement = {
  type: number;
  id: number;
  name?: string;
  longName?: string;
};

type WeeklyPeriod = {
  id: number;
  lessonNumber?: number;
  date: number;
  startTime: number;
  endTime: number;
  elements?: { type: number; id: number; state?: string }[];
  is?: { cancelled?: boolean };
};

type WeeklyDataResponse = {
  data?: {
    result?: {
      data?: {
        elements?: WeeklyElement[];
        elementPeriods?: Record<string, WeeklyPeriod[]>;
      };
    };
  };
};

// Date as YYYYMMDD int -> local Date (midnight)
function untisDateToDate(date: number): Date {
  return new Date(
    Math.floor(date / 10000),
    (Math.floor(date / 100) % 100) - 1,
    date % 100,
  );
}

function toIsoDateString(d: Date): string {
  const y = d.getFullYear();
  const m = (d.getMonth() + 1).toString().padStart(2, "0");
  const day = d.getDate().toString().padStart(2, "0");
  return `${y}-${m}-${day}`;
}

// ISO dates of the Mondays of every week overlapping [startDate, endDate]
function weekStartsInRange(startDate: number, endDate: number): string[] {
  const monday = untisDateToDate(startDate);
  monday.setDate(monday.getDate() - ((monday.getDay() + 6) % 7));
  const end = untisDateToDate(endDate);
  const weeks: string[] = [];
  for (const d = monday; d <= end; d.setDate(d.getDate() + 7)) {
    weeks.push(toIsoDateString(d));
  }
  return weeks;
}

function toLesson(
  period: WeeklyPeriod,
  elementsByKey: Map<string, WeeklyElement>,
): UntisLesson {
  const refs = (type: UntisElementType): UntisElementPartial[] =>
    (period.elements ?? [])
      .filter((e) => e.type === type && e.state !== "ABSENT")
      .map((e) => {
        const element = elementsByKey.get(`${type}-${e.id}`);
        return {
          id: e.id,
          name: element?.name,
          longName: element?.longName,
        };
      });

  return {
    id: period.id,
    date: period.date,
    startTime: period.startTime,
    endTime: period.endTime,
    kl: refs(UntisElementType.Class),
    su: refs(UntisElementType.Subject),
    ro: refs(UntisElementType.Room),
    te: refs(UntisElementType.Teacher),
    lsnumber: period.lessonNumber,
    type: period.is?.cancelled ? "CANCELLED" : undefined,
  };
}

export class WebUntisClient {
  private async get<T>(path: string, label: string): Promise<T> {
    const startTime = Date.now();
    log(`API call: ${label}`);

    const response = await fetchWithNetworkError(`${API_URL}/${path}`, {
      headers: { "User-Agent": CLIENT, Cookie: SCHOOL_COOKIE },
    });
    const duration = Date.now() - startTime;

    if (response.status === 403) {
      logError(`API error: ${label} - public access denied (${duration}ms)`);
      throw new WebUntisPublicAccessError();
    }
    if (!response.ok) {
      logError(`API error: ${label} - HTTP ${response.status} (${duration}ms)`);
      throw new WebUntisHttpError(response.status);
    }

    const json = (await response.json()) as T;
    log(`API success: ${label} (${duration}ms)`);
    return json;
  }

  private async getElements(type: UntisElementType): Promise<UntisElement[]> {
    const json = await this.get<PageConfigResponse>(
      `pageconfig?type=${type}`,
      `elements type=${type}`,
    );
    return (json.data?.elements ?? []).flatMap(({ id, name, longName }) => {
      const displayName = name || longName;
      return displayName
        ? [{ id, name: displayName, longName: longName || displayName }]
        : [];
    });
  }

  async getClasses(): Promise<UntisElement[]> {
    return this.getElements(UntisElementType.Class);
  }

  async getRooms(): Promise<UntisElement[]> {
    return this.getElements(UntisElementType.Room);
  }

  // Get all lessons of one week for a class or room
  private async getWeek(
    elementType: UntisElementType,
    elementId: number,
    weekDate: string,
  ): Promise<UntisLesson[]> {
    const json = await this.get<WeeklyDataResponse>(
      `data?elementType=${elementType}&elementId=${elementId}&date=${weekDate}&formatId=1`,
      `timetable type=${elementType} id=${elementId} week=${weekDate}`,
    );
    const data = json.data?.result?.data;

    const elementsByKey = new Map<string, WeeklyElement>();
    for (const element of data?.elements ?? []) {
      elementsByKey.set(`${element.type}-${element.id}`, element);
    }

    const periods = data?.elementPeriods?.[String(elementId)] ?? [];
    return periods.map((period) => toLesson(period, elementsByKey));
  }

  // Get the timetable of a class (or room) between two YYYYMMDD dates
  async getTimetable(
    elementId: number,
    startDate: number,
    endDate: number,
    elementType: UntisElementType = UntisElementType.Class,
  ): Promise<UntisLesson[]> {
    const weeks = await Promise.all(
      weekStartsInRange(startDate, endDate).map((week) =>
        this.getWeek(elementType, elementId, week),
      ),
    );
    return weeks
      .flat()
      .filter((lesson) => lesson.date >= startDate && lesson.date <= endDate);
  }
}
