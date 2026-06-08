import { TextPromptModal, TimetableView } from "@/components/untis";
import { useAppTheme } from "@/contexts/theme-context";
import { getMonday } from "@/utils/untis-helpers";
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
import { ActivityIndicator, StyleSheet, View, Alert } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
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
      <SafeAreaView style={styles.container}>
        <View style={styles.loadingContainer}>
          <ActivityIndicator size="large" color={colors.primary} />
        </View>
      </SafeAreaView>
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
    <SafeAreaView edges={["left", "right", "bottom"]} style={styles.container}>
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
    </SafeAreaView>
  );
}

function Timetable({ classId, courseName }: TimetableProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();
  const router = useRouter();
  const queryClient = useQueryClient();

  const [pcNameModal, setPcNameModal] = useState(false);

  const handlePressEvent = useCallback((event: OnEventResponse) => {
    const startDate = new Date(event.start.dateTime ?? "");
    const endDate = new Date(event.end.dateTime ?? "");
    const start = startDate.toLocaleTimeString([], {
      hour: "2-digit",
      minute: "2-digit",
    });
    const end = endDate.toLocaleTimeString([], {
      hour: "2-digit",
      minute: "2-digit",
    });
    const title = event.fullTitle || event.title || "";
    const lines: string[] = [`🕐 ${start} - ${end}`];
    if (event.location) {
      lines.push(`📍 ${event.location}`);
    }
    Alert.alert(title, lines.join("\n"));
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
    <SafeAreaView edges={["left", "right", "bottom"]} style={styles.container}>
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

      <TextPromptModal
        visible={pcNameModal}
        title={t("untis.personalize.name_title")}
        message={t("untis.personalize.name_message")}
        placeholder={t("untis.personalize.name_placeholder")}
        submitLabel={t("untis.personalize.save")}
        onSubmit={handlePCNameSubmit}
        onCancel={() => setPcNameModal(false)}
      />
    </SafeAreaView>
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
