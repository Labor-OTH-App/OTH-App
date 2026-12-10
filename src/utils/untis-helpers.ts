// One entry per subject in a calendar. A semester timetable is usually under 15
// subjects, so 24 is enough. A color repeats only when a calendar has more.
// Each color stays dark enough for white lecture text.
export const COURSE_COLORS = [
  "#1565C0",
  "#C62828",
  "#2E7D32",
  "#6A1B9A",
  "#BF360C",
  "#006064",
  "#C2185B",
  "#3949AB",
  "#827717",
  "#6D4C41",
  "#0277BD",
  "#D32F2F",
  "#00796B",
  "#5E4BD1",
  "#AD1457",
  "#33691E",
  "#3D6D7A",
  "#4527A0",
  "#9E6A03",
  "#0D47A1",
  "#880E4F",
  "#1B5E20",
  "#455A64",
  "#B71C1C",
] as const;

type ColorableEvent = {
  color: string;
  colorKey?: string;
  subjectId?: number;
  title: string;
};

function subjectColorKey(event: ColorableEvent): string {
  if (event.colorKey) {
    return event.colorKey;
  }
  if (event.subjectId) {
    return `subject:${event.subjectId}`;
  }
  return `title:${event.title}`;
}

// First subject in this list gets the first color, and so on.
// Each call starts over, so another calendar may use the same colors.
export function assignUniqueSubjectColors<T extends ColorableEvent>(
  events: T[],
): T[] {
  const keys: string[] = [];
  const seen = new Set<string>();
  for (const event of events) {
    const key = subjectColorKey(event);
    if (!seen.has(key)) {
      seen.add(key);
      keys.push(key);
    }
  }
  keys.sort((a, b) => a.localeCompare(b, undefined, { numeric: true }));

  const colorByKey = new Map<string, string>();
  keys.forEach((key, index) => {
    const color =
      COURSE_COLORS[index % COURSE_COLORS.length] ?? COURSE_COLORS[0];
    colorByKey.set(key, color);
  });

  return events.map((event) => ({
    ...event,
    color: colorByKey.get(subjectColorKey(event)) ?? COURSE_COLORS[0],
  }));
}

// Helper to convert untis date/time to Date object
export function parseUntisDateTime(date: number, time: number): Date {
  const dStr = date.toString(); // 20260112
  const year = parseInt(dStr.substring(0, 4));
  const month = parseInt(dStr.substring(4, 6)) - 1;
  const day = parseInt(dStr.substring(6, 8));

  // time 800 -> 08:00, 1430 -> 14:30
  const hour = Math.floor(time / 100);
  const minute = time % 100;

  return new Date(year, month, day, hour, minute);
}

// Returns the Monday of the given date's week at local midnight
export function getMonday(d: Date): Date {
  d = new Date(d);
  const day = d.getDay();
  const diff = d.getDate() - day + (day === 0 ? -6 : 1);
  d.setDate(diff);
  d.setHours(0, 0, 0, 0);
  return d;
}

export function formatDateToUntis(d: Date): number {
  const y = d.getFullYear();
  const m = (d.getMonth() + 1).toString().padStart(2, "0");
  const day = d.getDate().toString().padStart(2, "0");
  return parseInt(`${y}${m}${day}`);
}

export function formatTimeToUntis(hours: number, minutes: number): number {
  return hours * 100 + minutes;
}

export function appDateLocale(language: string): string {
  return language.toLowerCase().startsWith("de") ? "de-DE" : "en-US";
}

export function formatDateForDisplay(d: Date, locale?: string): string {
  const effectiveLocale = locale || "de-DE";
  return d.toLocaleDateString(effectiveLocale, {
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
  });
}

// Renders an "HH:MM" string in the user's language (24h for de, 12h AM/PM for en).
export function localizeTime(hhmm: string, language: string): string {
  const [h, m] = hhmm.split(":").map(Number);
  if (h === undefined || m === undefined || isNaN(h) || isNaN(m)) {
    return hhmm;
  }
  const locale = appDateLocale(language);
  return new Date(2000, 0, 1, h, m).toLocaleTimeString(locale, {
    hour: locale === "de-DE" ? "2-digit" : "numeric",
    minute: "2-digit",
  });
}

export function formatTimeForDisplay(hours: number, minutes: number): string {
  return `${hours.toString().padStart(2, "0")}:${minutes.toString().padStart(2, "0")}`;
}

// Formats the local calendar date as YYYY-MM-DD (no UTC conversion)
export function toIsoDate(d: Date): string {
  if (isNaN(d.getTime())) {
    throw new Error("Failed to convert date to ISO format");
  }
  const y = d.getFullYear();
  const m = (d.getMonth() + 1).toString().padStart(2, "0");
  const day = d.getDate().toString().padStart(2, "0");
  return `${y}-${m}-${day}`;
}

// Parses a date string; date-only strings (YYYY-MM-DD) are read as local
// midnight instead of UTC midnight like `new Date()` would.
export function parseIsoDate(str: string): Date {
  const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(str);
  if (match) {
    return new Date(Number(match[1]), Number(match[2]) - 1, Number(match[3]));
  }
  return new Date(str);
}
