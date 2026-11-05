import i18n from "@/i18n";
import type { UntisLesson } from "@/services/webuntis-client";
import { parseUntisDateTime } from "./untis-helpers";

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
    te: teachers = [],
    activityType = "",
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
    fullTitle =
      subject.longname ?? subject.longName ?? subject.name ?? unknownSubject;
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
    activityType,
    color: "",
    subjectId,
    rawName: title,
    lecturers,
  };
}
