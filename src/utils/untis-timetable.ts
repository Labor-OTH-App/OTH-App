import { useUntisContext } from "@/contexts/untis-client-context";
import { useAutologin } from "@/utils/untis-autologin";
import { PERSONALIZED_LIST_QUERY_KEY } from "@/utils/untis-courses";
import {
    formatDateToUntis,
    formatTimeForDisplay,
    getMonday,
} from "@/utils/untis-helpers";
import {
    COURSE_PREFS_QUERY_KEY,
    loadCoursePrefs,
    loadPersonalizedList,
} from "@/utils/untis-storage";
import { useQuery } from "@tanstack/react-query";
import { useMemo } from "react";

export type CurrentLesson = {
  subject: string;
  room: string;
  startTime: string;
  endTime: string;
  isNow: boolean;
};

export type CurrentLessonResult =
  | { type: "lesson"; lesson: CurrentLesson }
  | { type: "free" }
  | { type: "no_credentials" }
  | { type: "error" };

/**
 * Resolves the active class ID from stored course prefs (plain or personalized).
 * Returns null while loading, undefined if no prefs are set up.
 */
export function useResolvedClassId(): number | null | undefined {
  const { data: prefs, isLoading: isPrefsLoading } = useQuery({
    queryKey: [COURSE_PREFS_QUERY_KEY],
    queryFn: loadCoursePrefs,
    staleTime: Infinity,
  });

  const isPcidPrefs = prefs != null && "pcid" in prefs;

  const { data: personalizedList = [], isLoading: isPcListLoading } = useQuery({
    queryKey: PERSONALIZED_LIST_QUERY_KEY,
    queryFn: loadPersonalizedList,
    staleTime: Infinity,
    enabled: isPcidPrefs,
  });

  return useMemo(() => {
    if (isPrefsLoading) return null;
    if (!prefs) return undefined;
    if ("pcid" in prefs) {
      if (isPcListLoading) return null;
      const pc = personalizedList.find((p) => p.id === prefs.pcid);
      return pc ? parseInt(pc.baseClassId) : undefined;
    }
    return parseInt(prefs.classId);
  }, [isPrefsLoading, prefs, isPcListLoading, personalizedList]);
}

/**
 * Returns the current or next lesson for today, or a status indicating
 * the user is free / not set up / still loading (null).
 */
export function useCurrentLesson(): CurrentLessonResult | null {
  const { client } = useUntisContext();
  const { isLoggedIn, isLoading: isLoginLoading } = useAutologin();
  const classId = useResolvedClassId();

  // classId: null = still loading, undefined = no prefs
  const isClassIdLoading = classId === null;
  const hasNoPrefs = classId === undefined;

  const now = useMemo(() => new Date(), []);

  const { data: timetable, isLoading: isTimetableLoading } = useQuery({
    queryKey: ["timetable-widget", classId],
    queryFn: async () => {
      const monday = getMonday(now);
      const startDate = formatDateToUntis(monday);
      const friday = new Date(monday);
      friday.setDate(monday.getDate() + 4);
      const endDate = formatDateToUntis(friday);
      return client.getTimetable(classId as number, startDate, endDate);
    },
    enabled: isLoggedIn && typeof classId === "number",
    staleTime: 5 * 60 * 1000,
  });

  return useMemo<CurrentLessonResult | null>(() => {
    if (isLoginLoading || isClassIdLoading) return null;
    if (hasNoPrefs) return { type: "no_credentials" };
    if (!isLoggedIn) return { type: "error" };
    if (classId === undefined) return { type: "error" };
    if (isTimetableLoading || !timetable) return null;

    const currentTime = now.getHours() * 100 + now.getMinutes();
    const todayInt = formatDateToUntis(now);

    const todayLessons = timetable
      .filter((l) => l.date === todayInt && l.type !== "CANCELLED")
      .sort((a, b) => a.startTime - b.startTime);

    const current = todayLessons.find(
      (l) => l.startTime <= currentTime && l.endTime >= currentTime,
    );
    const next = todayLessons.find((l) => l.startTime > currentTime);
    const target = current ?? next;

    if (!target) {
      return { type: "free" };
    }

    const subjectName = target.su[0]?.name ?? target.su[0]?.longName ?? "?";
    const roomName = target.ro[0]?.name ?? "";
    const startH = Math.floor(target.startTime / 100);
    const startM = target.startTime % 100;
    const endH = Math.floor(target.endTime / 100);
    const endM = target.endTime % 100;

    return {
      type: "lesson",
      lesson: {
        subject: subjectName,
        room: roomName,
        startTime: formatTimeForDisplay(startH, startM),
        endTime: formatTimeForDisplay(endH, endM),
        isNow: !!current,
      },
    };
  }, [
    isLoginLoading,
    isClassIdLoading,
    hasNoPrefs,
    isLoggedIn,
    classId,
    isTimetableLoading,
    timetable,
    now,
  ]);
}
