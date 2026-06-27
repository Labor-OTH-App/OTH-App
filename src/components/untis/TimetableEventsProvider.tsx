import { useUntisContext } from "@/contexts/untis-client-context";
import type { UntisLesson } from "@/services/webuntis-client";
import {
  formatDateToUntis,
  getColorForSubject,
  getMonday,
  parseUntisDateTime,
  toIsoDate,
} from "@/utils/untis-helpers";
import {
  type InfiniteData,
  useInfiniteQuery,
  usePrefetchInfiniteQuery,
  useQueryClient,
  type UseInfiniteQueryOptions,
} from "@tanstack/react-query";
import { useState } from "react";

const addWeeks = (dateStr: string, weeks: number) => {
  const d = new Date(dateStr);
  d.setDate(d.getDate() + weeks * 7);
  return toIsoDate(d);
};

const createEventId = (lesson: UntisLesson) =>
  `${lesson.id}-${lesson.date}-${lesson.startTime}-${lesson.endTime}-${lesson.su[0]?.id ?? "x"}-${lesson.ro[0]?.id ?? "x"}`;

type TimetableEvent = {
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

type TimetableLesson = UntisLesson & {
  activityType?: string;
  su: (UntisLesson["su"][number] & { longname?: string })[];
  ro: UntisLesson["ro"][number][];
};

type TimetablePage = {
  offsetDate: string;
  lessons: UntisLesson[];
};

type TimetableWeekQueryKey = readonly ["timetable", number, string?];

const getWeekRange = (weekStart: string) => {
  const monday = new Date(weekStart);
  const endDate = new Date(monday);
  endDate.setDate(monday.getDate() + 6);

  return {
    start: formatDateToUntis(monday),
    end: formatDateToUntis(endDate),
  };
};

export type TimetableEventsConsumerArgs = {
  pivotDate: Date;
  events: TimetableEvent[];
  isLoading: boolean;
  refetch: () => void;
  onDateChanged: (date: string) => void;
};
export type TimetableEventsConsumer = (
  args: TimetableEventsConsumerArgs,
) => React.ReactNode;

export type TimetableEventsProviderProps = {
  classId: number;
  consumer: TimetableEventsConsumer;
};
export function TimetableEventsProvider({
  classId,
  consumer,
}: TimetableEventsProviderProps) {
  const { client } = useUntisContext();
  const queryClient = useQueryClient();
  const [currentDate] = useState(new Date());
  const pivotDate = getMonday(currentDate);
  const pivotIso = toIsoDate(pivotDate);

  const fetchWeekLessons = async (
    weekStart: string,
  ): Promise<TimetablePage> => {
    const { start, end } = getWeekRange(weekStart);
    const lessons = await client.getTimetable(classId, start, end);
    return {
      offsetDate: weekStart,
      lessons,
    };
  };

  const queryKey: TimetableWeekQueryKey = ["timetable", classId, pivotIso];

  const queryOptions = {
    queryKey,
    initialPageParam: pivotIso,
    enabled: classId !== 0,
    staleTime: 30 * 60 * 1000,
    queryFn: ({ pageParam }) => fetchWeekLessons(pageParam),
    getNextPageParam: (lastPage: TimetablePage) =>
      addWeeks(lastPage.offsetDate, 1),
    getPreviousPageParam: (firstPage: TimetablePage) =>
      addWeeks(firstPage.offsetDate, -1),
  } satisfies UseInfiniteQueryOptions<
    TimetablePage,
    Error,
    InfiniteData<TimetablePage>,
    TimetableWeekQueryKey,
    string
  >;

  usePrefetchInfiniteQuery({
    ...queryOptions,
    pages: 3,
  });

  const {
    data,
    isLoading,
    fetchNextPage,
    fetchPreviousPage,
    hasNextPage,
    hasPreviousPage,
    refetch,
  } = useInfiniteQuery(queryOptions);

  const getWeekQueryKey = (weekStart: string): TimetableWeekQueryKey => [
    "timetable",
    classId,
    weekStart,
  ];

  const fetchTwoPagesAhead = async () => {
    const pages = data?.pages;
    if (!pages || pages.length === 0) {
      return;
    }
    await fetchNextPage();

    const lastPage = pages[pages.length - 1];
    if (!lastPage) {
      return;
    }
    const nextWeek = addWeeks(lastPage.offsetDate, 2);

    const nextPage = await queryClient.fetchQuery({
      queryKey: getWeekQueryKey(nextWeek),
      staleTime: 30 * 60 * 1000,
      queryFn: () => fetchWeekLessons(nextWeek),
    });

    queryClient.setQueryData<InfiniteData<TimetablePage, string>>(
      queryKey,
      (old) => {
        if (!old?.pages) {
          return old;
        }

        if (old.pages.some((page) => page.offsetDate === nextWeek)) {
          return old;
        }

        return {
          ...old,
          pages: [...old.pages, nextPage],
        };
      },
    );
  };

  const handleDateChanged = (date: string) => {
    const pages = data?.pages;
    if (!pages || pages.length === 0) {
      return;
    }
    const newDate = new Date(date);
    const mondayStr = toIsoDate(getMonday(newDate));

    const firstPage = pages[0];
    const lastPage = pages[pages.length - 1];
    if (!firstPage || !lastPage) {
      return;
    }

    const firstPageDate = firstPage.offsetDate;
    const lastPageDate = lastPage.offsetDate;
    const prefetchThreshold = addWeeks(lastPageDate, -1);

    if (mondayStr >= prefetchThreshold && hasNextPage) {
      void fetchTwoPagesAhead();
    }

    if (mondayStr <= firstPageDate && hasPreviousPage) {
      void fetchPreviousPage();
    }
  };

  const events = dataToEvents(data);

  return consumer({
    pivotDate,
    events,
    isLoading,
    refetch,
    onDateChanged: handleDateChanged,
  });
}

function dataToEvents(data?: InfiniteData<TimetablePage>) {
  if (!data?.pages) {
    return [];
  }

  const existingIds = new Set<string>();
  return data.pages.flatMap(({ lessons }) =>
    lessons.reduce<TimetableEvent[]>((events, lesson: TimetableLesson) => {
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

      if (existingIds.has(id)) {
        return events;
      }

      existingIds.add(id);
      events.push({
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
      });

      return events;
    }, []),
  );
}
