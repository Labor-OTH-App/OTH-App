import i18n from "@/i18n";
import type { UntisLesson } from "@/services/webuntis-client";
import type { OnEventResponse } from "@howljs/calendar-kit";
import { formatTimeForDisplay, parseUntisDateTime } from "./untis-helpers";

export type TimetableEvent = {
  id: string;
  title: string;
  fullTitle: string;
  start: { dateTime: string };
  end: { dateTime: string };
  location: string;
  activityType: string;
  color: string;
  colorKey?: string;
  subjectId?: number;
  rawName?: string;
  lecturers?: string;
};

const createEventId = (lesson: UntisLesson) =>
  `${lesson.id}-${lesson.date}-${lesson.startTime}-${lesson.endTime}-${lesson.su[0]?.id ?? "x"}-${lesson.ro[0]?.id ?? "x"}`;

export function untisLessonToCalendarEvent(
  lesson: UntisLesson,
): TimetableEvent {
  const {
    date,
    startTime,
    endTime,
    su: [subject],
    ro: rooms,
    te: teachers = [],
  } = lesson;

  const formatTimeToEvent = (time: number) => {
    const dateTime = parseUntisDateTime(date, time).toISOString();
    return { dateTime };
  };

  const unknownSubject = i18n.t("untis.unknown_subject");
  let title = unknownSubject;
  let fullTitle = unknownSubject;
  let subjectId = 0;
  if (subject) {
    title = subject.name ?? unknownSubject;
    fullTitle = subject.longName ?? subject.name ?? unknownSubject;
    subjectId = subject.id;
  }

  const location = rooms
    .map(({ name }) => name)
    .filter(Boolean)
    .join(", ");

  const lecturers = teachers
    .map(({ name, longName }) => longName ?? name)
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
    activityType: "",
    color: "",
    subjectId,
    rawName: title,
    lecturers,
  };
}

export type LectureDetails = {
  title: string;
  time: string;
  location?: string;
  lecturers?: string;
};

// Details of a pressed calendar event for the lecture detail popup
export function getLectureDetails(event: OnEventResponse): LectureDetails {
  const startDate = new Date(event.start.dateTime ?? "");
  const endDate = new Date(event.end.dateTime ?? "");
  const start = formatTimeForDisplay(
    startDate.getHours(),
    startDate.getMinutes(),
  );
  const end = formatTimeForDisplay(endDate.getHours(), endDate.getMinutes());
  const optionalText = (value: unknown) =>
    typeof value === "string" && value ? value : undefined;

  return {
    title: event.fullTitle || event.title || "",
    time: `${start} - ${end}`,
    location: optionalText(event.location),
    lecturers: optionalText(event.lecturers),
  };
}
