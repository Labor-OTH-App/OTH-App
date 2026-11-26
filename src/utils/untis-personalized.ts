import type { CustomCourse, PersonalizedCalendar } from "@/utils/untis-storage";

import { assignUniqueSubjectColors } from "./untis-helpers";
import type { TimetableEvent } from "./untis-lesson";

export function buildPersonalizedEvents(
  rawEvents: TimetableEvent[],
  pc: PersonalizedCalendar,
): TimetableEvent[] {
  const hidden = new Set(pc.hiddenSubjectIds);
  const filtered = rawEvents
    .filter((e) => !e.subjectId || !hidden.has(e.subjectId))
    .map((e) => {
      const override = e.subjectId ? pc.renames[e.subjectId] : undefined;
      if (!override) {
        return e;
      }
      return { ...e, title: override, fullTitle: override };
    });

  const custom = generateCustomEvents(pc.customCourses);
  return assignUniqueSubjectColors([...filtered, ...custom]);
}

function generateCustomEvents(customCourses: CustomCourse[]): TimetableEvent[] {
  if (customCourses.length === 0) {
    return [];
  }

  const WEEKS_BACK = 8;
  const WEEKS_FORWARD = 40;
  const today = new Date();
  const centerMonday = new Date(today);
  centerMonday.setDate(today.getDate() - ((today.getDay() + 6) % 7));
  centerMonday.setHours(0, 0, 0, 0);

  const out: TimetableEvent[] = [];
  for (let w = -WEEKS_BACK; w <= WEEKS_FORWARD; w++) {
    const monday = new Date(centerMonday);
    monday.setDate(centerMonday.getDate() + w * 7);
    const weekKey = monday.toISOString().split("T")[0];

    for (const c of customCourses) {
      if (!weekMatchesRecurrence(monday, c)) {
        continue;
      }

      const date = new Date(monday);
      date.setDate(monday.getDate() + (c.dayOfWeek - 1));
      const [sh, sm] = c.startTime.split(":").map((n) => parseInt(n, 10));
      const [eh, em] = c.endTime.split(":").map((n) => parseInt(n, 10));

      if ([sh, sm, eh, em].some((v) => v !== undefined && isNaN(v))) {
        continue;
      }

      const start = new Date(date);
      start.setHours(sh ?? 0, sm ?? 0, 0, 0);
      const end = new Date(date);
      end.setHours(eh ?? 0, em ?? 0, 0, 0);

      out.push({
        id: `custom-${c.id}-${weekKey}`,
        title: c.title,
        fullTitle: c.title,
        start: { dateTime: start.toISOString() },
        end: { dateTime: end.toISOString() },
        location: c.location ?? "",
        activityType: "custom",
        color: "",
        colorKey: `custom:${c.id}`,
      });
    }
  }
  return out;
}

function weekMatchesRecurrence(weekMonday: Date, c: CustomCourse): boolean {
  const interval = c.weekInterval && c.weekInterval > 0 ? c.weekInterval : 1;
  if (interval === 1) {
    return true;
  }
  if (!c.firstDate) {
    return true;
  }

  const first = new Date(c.firstDate);
  if (isNaN(first.getTime())) {
    return true;
  }

  const firstMonday = new Date(first);
  const dayShift = (first.getDay() + 6) % 7;
  firstMonday.setDate(first.getDate() - dayShift);
  firstMonday.setHours(0, 0, 0, 0);

  const msPerWeek = 7 * 24 * 60 * 60 * 1000;
  const diffWeeks = Math.round(
    (weekMonday.getTime() - firstMonday.getTime()) / msPerWeek,
  );
  return diffWeeks >= 0 && diffWeeks % interval === 0;
}

export function mondayPlusDay(monday: Date, dayOfWeek: number): Date {
  const d = new Date(monday);
  d.setDate(monday.getDate() + (dayOfWeek - 1));
  d.setHours(0, 0, 0, 0);
  return d;
}
