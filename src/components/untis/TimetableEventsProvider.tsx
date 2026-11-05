import { useUntisContext } from "@/contexts/untis-client-context";
import type { UntisLesson } from "@/services/webuntis-client";
import {
  assignUniqueSubjectColors,
  formatDateToUntis,
  getMonday,
  parseIsoDate,
  toIsoDate,
} from "@/utils/untis-helpers";
import {
  untisLessonToCalendarEvent,
  type TimetableEvent,
  type TimetableLesson,
} from "@/utils/untis-lesson";
import {
  useInfiniteQuery,
  usePrefetchInfiniteQuery,
  useQueryClient,
  type InfiniteData,
  type UseInfiniteQueryOptions,
} from "@tanstack/react-query";
import { useState } from "react";

const addWeeks = (dateStr: string, weeks: number) => {
  const d = parseIsoDate(dateStr);
  d.setDate(d.getDate() + weeks * 7);
  return toIsoDate(d);
};

type TimetablePage = {
  offsetDate: string;
  lessons: UntisLesson[];
};

type TimetableWeekQueryKey = readonly ["timetable", number, string?];

const getWeekRange = (weekStart: string) => {
  const monday = parseIsoDate(weekStart);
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
    const [lessons, teachers] = await Promise.all([
      client.getTimetable(classId, start, end),
      client.getWeeklyTeachers(classId, weekStart),
    ]);
    return {
      offsetDate: weekStart,
      lessons: lessons.map((lesson) => ({
        ...lesson,
        te: teachers.get(lesson.id) ?? lesson.te,
      })),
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
    const newDate = parseIsoDate(date);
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
  const events = data.pages.flatMap(({ lessons }) =>
    lessons.reduce<TimetableEvent[]>((pageEvents, lesson: TimetableLesson) => {
      const event = untisLessonToCalendarEvent(lesson);
      const { id } = event;

      if (existingIds.has(id)) {
        return pageEvents;
      }

      existingIds.add(id);
      pageEvents.push(event);

      return pageEvents;
    }, []),
  );
  return assignUniqueSubjectColors(events);
}
