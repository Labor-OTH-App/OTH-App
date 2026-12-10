import {
  type CourseInfo,
  CourseSelection,
} from "@/components/untis/course-selection";
import { useAppTheme } from "@/contexts/theme-context";
import { WebUntisPublicAccessError } from "@/services/webuntis-client";
import type { StoredCoursePrefs } from "@/utils/untis-storage";
import { COURSE_PREFS_QUERY_KEY, saveCoursePrefs } from "@/utils/untis-storage";
import { useRouter } from "expo-router";
import { useTranslation } from "react-i18next";
import { Alert, StyleSheet, View } from "react-native";
import {
  useAvailableCourses,
  useStarredCourseMutation,
  useStarredCourses,
  usePersonalizedList,
} from "@/utils/untis-courses";
import { useQueryClient } from "@tanstack/react-query";

export default function CourseSearchScreen() {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const router = useRouter();
  const { t } = useTranslation();
  const queryClient = useQueryClient();

  const { data: starredCourses = new Set(), isLoading: starredCoursesLoading } =
    useStarredCourses();

  const {
    data: availableCourses = [],
    isLoading: loading,
    isError,
    error,
  } = useAvailableCourses();
  const { data: personalizedCalendars = [], isLoading: personalizedLoading } =
    usePersonalizedList();

  if (isError) {
    Alert.alert(
      t("errors.failed_to_load_courses"),
      error instanceof WebUntisPublicAccessError
        ? t("errors.public_access_disabled")
        : error.message,
    );
  }

  const toggleStarMutation = useStarredCourseMutation();

  const pushCoursePrefs = async (prefs: StoredCoursePrefs) => {
    await saveCoursePrefs(prefs);
    queryClient.setQueryData([COURSE_PREFS_QUERY_KEY], prefs);
  };

  const selectCourse = async ({ id, name }: CourseInfo) => {
    await pushCoursePrefs({ classId: id.toString(), courseName: name });
    router.push(`/untis/${id}?courseName=${encodeURIComponent(name)}`);
  };

  const selectPersonalized = async (pcId: string) => {
    const target = personalizedCalendars.find(
      (calendar) => calendar.id === pcId,
    );
    if (!target) {
      return;
    }

    await pushCoursePrefs({ pcid: pcId });

    router.push({
      pathname: "/untis/personalized/[pcid]",
      params: {
        pcid: target.id,
      },
    });
  };

  const handleToggleStar = (courseId: number) => {
    toggleStarMutation.mutate({ courseId, starredCourses });
  };

  return (
    <View style={styles.container}>
      <CourseSelection
        courses={availableCourses}
        starredIds={starredCourses}
        loading={loading || starredCoursesLoading || personalizedLoading}
        onSelectCourse={selectCourse}
        onToggleStar={handleToggleStar}
        onSelectPersonalized={selectPersonalized}
        personalizedList={personalizedCalendars.map(
          ({ id, name, baseClassName }) => ({
            id,
            name,
            baseClassName,
          }),
        )}
      />
    </View>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
  });
