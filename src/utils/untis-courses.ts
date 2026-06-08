import type { CourseInfo } from "@/components/untis";
import { useUntisContext } from "@/contexts/untis-client-context";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import {
  loadPersonalizedList,
  loadStarredCourses,
  saveStarredCourses,
} from "./untis-storage";

export type SearchCourseData = {
  starredCourses: CourseInfo[];
  otherCourses: CourseInfo[];
};

function compareCourses(a: CourseInfo, b: CourseInfo) {
  return a.name.localeCompare(b.name);
}

export function applyCourseQuery(
  searchQuery: string,
  starredCourseIds: Set<number>,
  courses: CourseInfo[],
): SearchCourseData {
  const normalizedQuery = searchQuery.toLowerCase();

  const filteredCourses = courses
    .filter(
      ({ name, longName }) =>
        name.toLowerCase().includes(normalizedQuery) ||
        longName.toLowerCase().includes(normalizedQuery),
    )
    .sort(compareCourses);

  const splitCourses = filteredCourses.reduce<SearchCourseData>(
    (result, course) => {
      if (starredCourseIds.has(course.id)) {
        result.starredCourses.push(course);
      } else {
        result.otherCourses.push(course);
      }
      return result;
    },
    { starredCourses: [], otherCourses: [] },
  );

  return splitCourses;
}

const STARRED_COURSES_QUERY_KEY = ["starredCourses"] as const;

export const PERSONALIZED_LIST_QUERY_KEY = ["personalizedCalendars"] as const;

export function useStarredCourses() {
  return useQuery({
    queryKey: STARRED_COURSES_QUERY_KEY,
    queryFn: loadStarredCourses,
    networkMode: "always",
    staleTime: Infinity,
    // Cache stores number[] (JSON-serializable). Convert to Set for consumers.
    select: (data): Set<number> =>
      new Set<number>(Array.isArray(data) ? data : []),
  });
}

type StarCourseMutationParams = {
  courseId: number;
  starredCourses: Set<number>;
};
export function useStarredCourseMutation() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: async ({
      courseId,
      starredCourses,
    }: StarCourseMutationParams) => {
      const newStarred = new Set(starredCourses);
      if (newStarred.has(courseId)) {
        newStarred.delete(courseId);
      } else {
        newStarred.add(courseId);
      }
      await saveStarredCourses(newStarred);
      return newStarred;
    },
    onSuccess: (newStarred) => {
      // Store as array so PersistQueryClientProvider can serialize it correctly.
      queryClient.setQueryData(STARRED_COURSES_QUERY_KEY, [...newStarred]);
    },
    networkMode: "always",
  });
}

export function useAvailableCourses() {
  const { client } = useUntisContext();
  return useQuery({
    queryKey: ["courses"],
    queryFn: async () => {
      const classes = await client.getClasses();
      const courses = classes.map<CourseInfo>(({ id, name, longName }) => ({
        id,
        name,
        longName: longName || name,
      }));
      courses.sort((a, b) => a.name.localeCompare(b.name));
      return courses;
    },
    staleTime: 60_000 * 60,
    gcTime: 0,
    networkMode: "always",
  });
}

export function usePersonalizedList() {
  return useQuery({
    queryKey: PERSONALIZED_LIST_QUERY_KEY,
    queryFn: loadPersonalizedList,
    staleTime: Infinity,
    networkMode: "always",
  });
}
