// Color palette for different courses/subjects
export const COURSE_COLORS = [
  "#4A90A4", // Teal blue
  "#7B68EE", // Medium slate blue
  "#E57373", // Light red
  "#81C784", // Light green
  "#FFB74D", // Orange
  "#64B5F6", // Light blue
  "#BA68C8", // Light purple
  "#4DB6AC", // Teal
  "#FF8A65", // Deep orange
  "#A1887F", // Brown
  "#90A4AE", // Blue grey
  "#F06292", // Pink
] as const;

export type CourseColorIndex = Exclude<
  keyof typeof COURSE_COLORS,
  keyof (readonly unknown[])
>;

export const getColorForSubject = (subjectId: number) => {
  const index = Math.abs(subjectId) % COURSE_COLORS.length;
  //this is safe since % will always return a number between 0 and COURSE_COLORS.length - 1
  return COURSE_COLORS[index as unknown as CourseColorIndex];
};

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

export function formatDateForDisplay(d: Date, locale?: string): string {
  const effectiveLocale = locale || "de-DE";
  return d.toLocaleDateString(effectiveLocale, {
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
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
