import type { UntisLesson } from "@/services/webuntis-client";
import { getColorForSubject, parseUntisDateTime } from "./untis-helpers";

export type TimetableEvent = {
  id: string;
  title: string;
  fullTitle: string;
  start: { dateTime: string };
  end: { dateTime: string };
  location: string;
  activityType: string;
  color: string;
  subjectId?: number;
  rawName?: string;
};

export type TimetableLesson = UntisLesson & {
  activityType?: string;
  su: (UntisLesson["su"][number] & { longname?: string })[];
  ro: UntisLesson["ro"][number][];
};

const createEventId = (lesson: UntisLesson) =>
  `${lesson.id}-${lesson.date}-${lesson.startTime}-${lesson.endTime}-${lesson.su[0]?.id ?? "x"}-${lesson.ro[0]?.id ?? "x"}`;

export function untisLessonToCalendarEvent(
  lesson: TimetableLesson,
): TimetableEvent {
  const {
    date,
    startTime,
    endTime,
    su: [subject],
    ro: rooms,
    activityType = "",
  } = lesson;

  const formatTimeToEvent = (time: number) => {
    const dateTime = parseUntisDateTime(date, time).toISOString();
    return { dateTime };
  };

  let title = "Unknown";
  let fullTitle = "Unknown";
  let subjectId = 0;
  if (subject) {
    title = subject.name ?? "Subject";
    fullTitle =
      subject.longname ?? subject.longName ?? subject.name ?? "Subject";
    subjectId = subject.id;
  }

  const location = rooms
    .map(({ name }) => name)
    .filter(Boolean)
    .join(", ");

  const id = createEventId(lesson);
  return {
    id,
    title,
    fullTitle,
    start: formatTimeToEvent(startTime),
    end: formatTimeToEvent(endTime),
    location,
    activityType,
    color: getColorForSubject(subjectId),
    subjectId,
    rawName: title,
  };
}
