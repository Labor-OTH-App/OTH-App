import { useUntisContext } from "@/contexts/untis-client-context";
import type { UntisLesson } from "@/services/webuntis-client";
import { useAutologin } from "@/utils/untis-autologin";
import { PERSONALIZED_LIST_QUERY_KEY } from "@/utils/untis-courses";
import {
  formatDateToUntis,
  formatTimeForDisplay,
  getMonday,
} from "@/utils/untis-helpers";
import {
  COURSE_PREFS_QUERY_KEY,
  type CustomCourse,
  type PersonalizedCalendar,
  loadCoursePrefs,
  loadPersonalizedList,
} from "@/utils/untis-storage";
import { useQuery } from "@tanstack/react-query";
import { useEffect, useMemo, useState } from "react";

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
 * Returns the route to navigate to when tapping the Untis widget.
 * Resolves to the timetable (plain or personalized) when a course is selected
 * and the user is logged in, otherwise falls back to the course selection screen.
 */
export function useUntisTargetRoute(): string {
  const { isLoggedIn } = useAutologin();

  const { data: prefs } = useQuery({
    queryKey: [COURSE_PREFS_QUERY_KEY],
    queryFn: loadCoursePrefs,
    staleTime: Infinity,
    networkMode: "always",
  });

  if (!isLoggedIn || !prefs) {
    return "/untis";
  }
  if ("pcid" in prefs) {
    return `/untis/personalized/${prefs.pcid}`;
  }
  return `/untis/${prefs.classId}`;
}

// ---------------------------------------------------------------------------
// Internal helpers
// ---------------------------------------------------------------------------

type LessonCandidate = {
  subjectName: string;
  room: string;
  startTime: number; // HHMM int
  endTime: number;
};

function lessonToCandidate(
  lesson: UntisLesson,
  pc: PersonalizedCalendar | null,
): LessonCandidate {
  const subjectId = lesson.su[0]?.id;
  const rawName = lesson.su[0]?.name ?? lesson.su[0]?.longName ?? "?";
  const subjectName =
    pc && subjectId ? (pc.renames[subjectId] ?? rawName) : rawName;
  return {
    subjectName,
    room: lesson.ro[0]?.name ?? "",
    startTime: lesson.startTime,
    endTime: lesson.endTime,
  };
}

/** Returns whether the given custom course recurs on the week containing `now`. */
function customCourseToCandidate(
  cc: CustomCourse,
  now: Date,
): LessonCandidate | null {
  const jsDay = now.getDay();
  const dotw = jsDay === 0 ? 7 : jsDay; // 1 = Mon … 7 = Sun
  if (cc.dayOfWeek !== dotw) {
    return null;
  }

  const interval = cc.weekInterval && cc.weekInterval > 0 ? cc.weekInterval : 1;
  if (interval > 1 && cc.firstDate) {
    const first = new Date(cc.firstDate);
    if (!isNaN(first.getTime())) {
      const toMonday = (d: Date) => {
        const m = new Date(d);
        m.setDate(d.getDate() - ((d.getDay() + 6) % 7));
        m.setHours(0, 0, 0, 0);
        return m;
      };
      const diffWeeks = Math.round(
        (toMonday(now).getTime() - toMonday(first).getTime()) /
          (7 * 24 * 60 * 60 * 1000),
      );
      if (diffWeeks < 0 || diffWeeks % interval !== 0) {
        return null;
      }
    }
  }

  const [sh, sm] = cc.startTime.split(":").map(Number);
  const [eh, em] = cc.endTime.split(":").map(Number);
  if ([sh, sm, eh, em].some((v) => isNaN(v ?? NaN))) {
    return null;
  }
  return {
    subjectName: cc.title,
    room: cc.location ?? "",
    startTime: (sh ?? 0) * 100 + (sm ?? 0),
    endTime: (eh ?? 0) * 100 + (em ?? 0),
  };
}

function candidateToResult(
  candidate: LessonCandidate,
  isNow: boolean,
): CurrentLessonResult {
  const startH = Math.floor(candidate.startTime / 100);
  const startM = candidate.startTime % 100;
  const endH = Math.floor(candidate.endTime / 100);
  const endM = candidate.endTime % 100;
  return {
    type: "lesson",
    lesson: {
      subject: candidate.subjectName,
      room: candidate.room,
      startTime: formatTimeForDisplay(startH, startM),
      endTime: formatTimeForDisplay(endH, endM),
      isNow,
    },
  };
}

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/**
 * Returns the current or next lesson for today, respecting personalized
 * calendar settings (hidden subjects, renames, custom courses).
 * Returns null while loading.
 */
export function useCurrentLesson(): CurrentLessonResult | null {
  const { client } = useUntisContext();
  const { isLoggedIn, isLoading: isLoginLoading } = useAutologin();

  const { data: prefs, isLoading: isPrefsLoading } = useQuery({
    queryKey: [COURSE_PREFS_QUERY_KEY],
    queryFn: loadCoursePrefs,
    staleTime: Infinity,
    networkMode: "always",
  });

  const isPcidPrefs = prefs != null && "pcid" in prefs;

  const { data: personalizedList = [], isLoading: isPcListLoading } = useQuery({
    queryKey: PERSONALIZED_LIST_QUERY_KEY,
    queryFn: loadPersonalizedList,
    staleTime: Infinity,
    networkMode: "always",
    enabled: isPcidPrefs,
  });

  const resolvedPrefs = useMemo(() => {
    if (isPrefsLoading) {
      return null;
    }
    if (!prefs) {
      return "no_prefs" as const;
    }
    if ("pcid" in prefs) {
      if (isPcListLoading) {
        return null;
      }
      const pc = personalizedList.find((p) => p.id === prefs.pcid) ?? null;
      if (!pc) {
        return "no_prefs" as const;
      }
      return { classId: parseInt(pc.baseClassId), pc };
    }
    return { classId: parseInt(prefs.classId), pc: null };
  }, [isPrefsLoading, prefs, isPcListLoading, personalizedList]);

  const classId =
    resolvedPrefs != null && resolvedPrefs !== "no_prefs"
      ? resolvedPrefs.classId
      : null;

  const [now, setNow] = useState(() => new Date());
  useEffect(() => {
    const id = setInterval(() => setNow(new Date()), 60_000);
    return () => clearInterval(id);
  }, []);

  const {
    data: timetable,
    isLoading: isTimetableLoading,
    isError: isTimetableError,
  } = useQuery({
    queryKey: ["timetable-widget", classId],
    queryFn: async () => {
      if (classId == null) {
        throw new Error("No class selected for timetable");
      }
      const monday = getMonday(now);
      const startDate = formatDateToUntis(monday);
      const friday = new Date(monday);
      friday.setDate(monday.getDate() + 4);
      const endDate = formatDateToUntis(friday);
      return client.getTimetable(classId, startDate, endDate);
    },
    enabled: isLoggedIn && classId != null,
    staleTime: 5 * 60 * 1000,
  });

  return useMemo<CurrentLessonResult | null>(() => {
    if (isLoginLoading || resolvedPrefs === null) {
      return null;
    }
    if (resolvedPrefs === "no_prefs") {
      return { type: "no_credentials" };
    }
    if (!isLoggedIn) {
      return { type: "error" };
    }
    if (isTimetableError) {
      return { type: "error" };
    }
    if (isTimetableLoading || !timetable) {
      return null;
    }

    const { pc } = resolvedPrefs;
    const hiddenIds = pc ? new Set(pc.hiddenSubjectIds) : null;

    const currentTime = now.getHours() * 100 + now.getMinutes();
    const todayInt = formatDateToUntis(now);

    // Build candidates from raw timetable (filter cancelled + hidden subjects)
    const regularCandidates: LessonCandidate[] = timetable
      .filter(
        (l) =>
          l.date === todayInt &&
          l.type !== "CANCELLED" &&
          (!hiddenIds || !l.su[0]?.id || !hiddenIds.has(l.su[0].id)),
      )
      .map((l) => lessonToCandidate(l, pc));

    // Merge in custom courses from the personalized calendar
    const customCandidates: LessonCandidate[] = pc
      ? pc.customCourses
          .map((cc) => customCourseToCandidate(cc, now))
          .filter((c): c is LessonCandidate => c !== null)
      : [];

    const allCandidates = [...regularCandidates, ...customCandidates].sort(
      (a, b) => a.startTime - b.startTime,
    );

    const current = allCandidates.find(
      (c) => c.startTime <= currentTime && c.endTime >= currentTime,
    );
    const next = allCandidates.find((c) => c.startTime > currentTime);
    const target = current ?? next;

    if (!target) {
      return { type: "free" };
    }

    return candidateToResult(target, !!current);
  }, [
    isLoginLoading,
    resolvedPrefs,
    isLoggedIn,
    isTimetableLoading,
    isTimetableError,
    timetable,
    now,
  ]);
}
