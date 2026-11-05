import { TextPromptModal, TimetableView } from "@/components/untis";
import { LectureDetailModal } from "@/components/untis/lecture-detail-modal";
import { useAppTheme } from "@/contexts/theme-context";
import { formatTimeForDisplay, getMonday } from "@/utils/untis-helpers";
import {
  loadCoursePrefs,
  makePersonalized,
  savePersonalizedList,
  loadPersonalizedList,
  COURSE_PREFS_QUERY_KEY,
} from "@/utils/untis-storage";
import { PERSONALIZED_LIST_QUERY_KEY } from "@/utils/untis-courses";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { Redirect, useLocalSearchParams, useRouter } from "expo-router";
import { useCallback, useState } from "react";
import { useTranslation } from "react-i18next";
import { ActivityIndicator, StyleSheet, View } from "react-native";
import { TimetableEventsProvider } from "@/components/untis/TimetableEventsProvider";
import type { OnEventResponse } from "@howljs/calendar-kit";

type TimetableProps = {
  classId: string;
  courseName: string;
};

export default function UntisTimetable() {
  const { timetable: classId, courseName } = useLocalSearchParams<{
    timetable?: string;
    courseName?: string;
  }>();

  if (classId && courseName) {
    return <Timetable classId={classId} courseName={courseName} />;
  }

  return <CoursePrefsTimetable />;
}

function CoursePrefsTimetable() {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { data: prefs, isLoading } = useQuery({
    queryKey: [COURSE_PREFS_QUERY_KEY],
    queryFn: async () => loadCoursePrefs(),
    staleTime: Infinity,
    networkMode: "always",
  });

  if (isLoading) {
    return (
      <View style={[styles.loadingContainer, styles.container]}>
        <ActivityIndicator size="large" color={colors.primary} />
      </View>
    );
  }

  if (!prefs) {
    return <EmptyTimetable />;
  }

  if ("pcid" in prefs) {
    return (
      <Redirect
        href={{
          pathname: "/untis/personalized/[pcid]",
          params: { pcid: prefs.pcid },
        }}
      />
    );
  }

  return <Timetable classId={prefs.classId} courseName={prefs.courseName} />;
}

function EmptyTimetable() {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const [pivot] = useState(getMonday(new Date()));
  const router = useRouter();

  return (
    <View style={styles.container}>
      <TimetableView
        courseName=""
        events={[]}
        loading={false}
        pivotDate={pivot}
        onDateChanged={() => {}}
        onChangeCourse={() => router.push("/untis")}
        onRefresh={() => {}}
        onPressEvent={() => {}}
        onPressEmpty={() => {}}
        onToggleEdit={() => router.push("/untis")}
        editing={false}
      />
    </View>
  );
}

function Timetable({ classId, courseName }: TimetableProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();
  const router = useRouter();
  const queryClient = useQueryClient();

  const [pcNameModal, setPcNameModal] = useState(false);
  const [lecturePopup, setLecturePopup] = useState<{
    title: string;
    time: string;
    location?: string;
    lecturers?: string;
  } | null>(null);

  const handlePressEvent = useCallback((event: OnEventResponse) => {
    const startDate = new Date(event.start.dateTime ?? "");
    const endDate = new Date(event.end.dateTime ?? "");
    const start = formatTimeForDisplay(
      startDate.getHours(),
      startDate.getMinutes(),
    );
    const end = formatTimeForDisplay(endDate.getHours(), endDate.getMinutes());
    const location =
      typeof event.location === "string" ? event.location : undefined;
    setLecturePopup({
      title: event.fullTitle || event.title || "",
      time: `${start} - ${end}`,
      location: location || undefined,
      lecturers:
        typeof event.lecturers === "string" && event.lecturers
          ? event.lecturers
          : undefined,
    });
  }, []);

  const handlePCNameSubmit = useCallback(
    async (rawValue: string) => {
      const name = rawValue.trim() || t("untis.personalize.default_name");
      const created = makePersonalized(name, classId, courseName);

      const existing = await queryClient.ensureQueryData({
        queryKey: PERSONALIZED_LIST_QUERY_KEY,
        queryFn: loadPersonalizedList,
      });

      const list = [...existing, created];
      queryClient.setQueryData(PERSONALIZED_LIST_QUERY_KEY, list);
      void savePersonalizedList(list);

      setPcNameModal(false);

      // Navigate to personalized view
      router.replace({
        pathname: "/untis/personalized/[pcid]",
        params: {
          timetable: classId,
          courseName,
          pcid: created.id,
          action: "edit",
        },
      });
    },
    [classId, courseName, queryClient, router, t],
  );

  return (
    <View style={styles.container}>
      <TimetableEventsProvider
        classId={parseInt(classId)}
        consumer={({
          pivotDate,
          events,
          isLoading,
          refetch,
          onDateChanged,
        }) => (
          <TimetableView
            courseName={courseName}
            events={events}
            loading={isLoading}
            pivotDate={pivotDate}
            onDateChanged={onDateChanged}
            onChangeCourse={() => router.push("/untis")}
            onRefresh={() => refetch()}
            onPressEvent={handlePressEvent}
            onPressEmpty={() => {}}
            onToggleEdit={() => setPcNameModal(true)}
            editing={false}
          />
        )}
      />

      <LectureDetailModal
        visible={lecturePopup !== null}
        title={lecturePopup?.title ?? ""}
        time={lecturePopup?.time ?? ""}
        location={lecturePopup?.location}
        lecturers={lecturePopup?.lecturers}
        closeLabel={t("untis.personalize.close")}
        onClose={() => setLecturePopup(null)}
      />

      <TextPromptModal
        visible={pcNameModal}
        title={t("untis.personalize.name_title")}
        message={t("untis.personalize.name_message")}
        placeholder={t("untis.personalize.name_placeholder")}
        submitLabel={t("untis.personalize.save")}
        onSubmit={handlePCNameSubmit}
        onCancel={() => setPcNameModal(false)}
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
    loadingContainer: {
      flex: 1,
      justifyContent: "center",
      alignItems: "center",
    },
  });
