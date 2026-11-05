import {
  type AddSubjectPayload,
  AddSubjectModal,
  TextPromptModal,
  TimetableView,
} from "@/components/untis";
import {
  LectureDetailModal,
  type LectureDetailAction,
} from "@/components/untis/lecture-detail-modal";
import { useAppTheme } from "@/contexts/theme-context";
import { formatTimeForDisplay, getMonday } from "@/utils/untis-helpers";
import {
  loadPersonalizedList,
  savePersonalizedList,
  saveCoursePrefs,
  COURSE_PREFS_QUERY_KEY,
  type CustomCourse,
  type PersonalizedCalendar,
} from "@/utils/untis-storage";
import { PERSONALIZED_LIST_QUERY_KEY } from "@/utils/untis-courses";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import type { OnEventResponse } from "@howljs/calendar-kit";
import { useLocalSearchParams, useRouter, Redirect } from "expo-router";
import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { useTranslation } from "react-i18next";
import { ActivityIndicator, Alert, StyleSheet, View } from "react-native";
import { TimetableEventsProvider } from "@/components/untis/TimetableEventsProvider";
import { buildPersonalizedEvents } from "@/utils/untis-personalized";

export default function PersonalTimetablePage() {
  const { action, pcid } = useLocalSearchParams<{
    action?: string;
    pcid?: string;
  }>();

  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();
  const router = useRouter();
  const queryClient = useQueryClient();
  const isEditing = action === "edit";
  const editAlertShownRef = useRef(false);

  const lastEventPressRef = useRef<number>(0);

  const [renameModal, setRenameModal] = useState<{
    visible: boolean;
    subjectId: number;
    current: string;
  }>({ visible: false, subjectId: 0, current: "" });
  const [renamePcModal, setRenamePcModal] = useState<{
    visible: boolean;
    current: string;
  }>({ visible: false, current: "" });
  const [addModal, setAddModal] = useState<{
    visible: boolean;
    day: number;
    start: string;
    end: string;
    firstMonday: Date;
  }>({
    visible: false,
    day: 1,
    start: "08:00",
    end: "09:30",
    firstMonday: getMonday(new Date()),
  });

  const { data: personalizedList = [], isLoading: personalizedLoading } =
    useQuery({
      queryKey: PERSONALIZED_LIST_QUERY_KEY,
      queryFn: loadPersonalizedList,
      staleTime: Infinity,
      networkMode: "always",
    });

  const updatePersonalizedList = useCallback(
    (next: PersonalizedCalendar[]) => {
      queryClient.setQueryData(PERSONALIZED_LIST_QUERY_KEY, next);
      void savePersonalizedList(next);
    },
    [queryClient],
  );

  const personalized = useMemo(() => {
    if (!pcid) {
      return null;
    }
    return personalizedList.find((p) => p.id === pcid) ?? null;
  }, [pcid, personalizedList]);

  // Derive IDs: Use URL params first, fallback to the stored data
  const classId = personalized?.baseClassId ?? "";
  const courseName = personalized?.baseClassName ?? "";
  const displayName = personalized?.name ?? courseName;

  useEffect(() => {
    if (!isEditing) {
      editAlertShownRef.current = false;
      return;
    }
    if (editAlertShownRef.current) {
      return;
    }

    editAlertShownRef.current = true;
    Alert.alert(
      t("untis.personalize.edit_alert_title"),
      t("untis.personalize.edit_alert_message"),
    );
  }, [isEditing, t]);

  const persistPersonalized = useCallback(
    (next: PersonalizedCalendar) => {
      const list = personalizedList.some((p) => p.id === next.id)
        ? personalizedList.map((p) => (p.id === next.id ? next : p))
        : [...personalizedList, next];
      updatePersonalizedList(list);
    },
    [personalizedList, updatePersonalizedList],
  );

  const handleResetPC = useCallback(() => {
    if (!personalized) {
      return;
    }
    persistPersonalized({
      ...personalized,
      hiddenSubjectIds: [],
      renames: {},
      customCourses: [],
    });
  }, [personalized, persistPersonalized]);

  const handleDeletePC = useCallback(() => {
    if (!personalized) {
      return;
    }
    const list = personalizedList.filter((p) => p.id !== personalized.id);
    updatePersonalizedList(list);
    // Clear the course pref so we don't redirect back to the deleted calendar
    void saveCoursePrefs(null as never);
    queryClient.setQueryData([COURSE_PREFS_QUERY_KEY], null);
    router.replace("/untis");
  }, [
    personalized,
    personalizedList,
    queryClient,
    router,
    updatePersonalizedList,
  ]);

  const handleToggleEdit = useCallback(() => {
    if (!classId || !pcid) {
      return;
    }

    if (isEditing) {
      router.replace({
        pathname: "/untis/personalized/[pcid]",
        params: { timetable: classId, courseName, pcid: pcid },
      });
    } else {
      router.replace({
        pathname: "/untis/personalized/[pcid]",
        params: { timetable: classId, courseName, pcid: pcid, action: "edit" },
      });
    }
  }, [classId, courseName, isEditing, pcid, router]);

  const handleRenamePcSubmit = useCallback(
    (rawValue: string) => {
      if (!personalized) {
        return;
      }
      const trimmed = rawValue.trim();
      persistPersonalized({
        ...personalized,
        name: trimmed || personalized.name,
      });
      setRenamePcModal({ visible: false, current: "" });
    },
    [personalized, persistPersonalized],
  );

  const handleRenameSubjectSubmit = useCallback(
    (rawValue: string) => {
      if (!personalized) {
        return;
      }
      const trimmed = rawValue.trim();
      const renames = { ...personalized.renames };
      if (trimmed === "") {
        delete renames[renameModal.subjectId];
      } else {
        renames[renameModal.subjectId] = trimmed;
      }
      persistPersonalized({ ...personalized, renames });
      setRenameModal({ visible: false, subjectId: 0, current: "" });
    },
    [personalized, persistPersonalized, renameModal.subjectId],
  );

  const handleAddSubmit = useCallback(
    (payload: AddSubjectPayload) => {
      if (!personalized) {
        return;
      }
      const firstOccurrence = mondayPlusDay(
        addModal.firstMonday,
        payload.dayOfWeek,
      );
      const course: CustomCourse = {
        id: `cc-${Date.now()}-${Math.floor(Math.random() * 10000)}`,
        title: payload.title,
        location: payload.location,
        dayOfWeek: payload.dayOfWeek as 1 | 2 | 3 | 4 | 5 | 6 | 7,
        startTime: payload.startTime as CustomCourse["startTime"],
        endTime: payload.endTime as CustomCourse["endTime"],
        weekInterval: payload.weekInterval,
        firstDate: firstOccurrence.toISOString(),
      };
      persistPersonalized({
        ...personalized,
        customCourses: [...personalized.customCourses, course],
      });
      setAddModal({ ...addModal, visible: false });
    },
    [addModal, personalized, persistPersonalized],
  );

  const removeCustomCourse = useCallback(
    (eventId: string) => {
      if (!personalized) {
        return;
      }
      const match = /^custom-(cc-\d+-\d+)-/.exec(eventId);
      const ccId = match ? match[1] : null;
      if (!ccId) {
        return;
      }
      persistPersonalized({
        ...personalized,
        customCourses: personalized.customCourses.filter((c) => c.id !== ccId),
      });
    },
    [personalized, persistPersonalized],
  );

  const [lecturePopup, setLecturePopup] = useState<{
    title: string;
    time: string;
    location?: string;
    lecturers?: string;
    actions: LectureDetailAction[];
  } | null>(null);

  const handlePressEvent = useCallback(
    (event: OnEventResponse) => {
      lastEventPressRef.current = Date.now();
      const startDate = new Date(event.start.dateTime ?? "");
      const endDate = new Date(event.end.dateTime ?? "");
      const start = formatTimeForDisplay(
        startDate.getHours(),
        startDate.getMinutes(),
      );
      const end = formatTimeForDisplay(
        endDate.getHours(),
        endDate.getMinutes(),
      );
      const title = event.fullTitle || event.title || "";
      const location =
        typeof event.location === "string" ? event.location : undefined;
      const actions: LectureDetailAction[] = [];

      if (isEditing && personalized) {
        if (event.activityType === "custom") {
          actions.push({
            label: t("untis.personalize.remove_custom"),
            destructive: true,
            onPress: () => removeCustomCourse(event.id),
          });
        } else {
          const subjectId = event.subjectId as number | undefined;
          if (subjectId) {
            const abbreviation = (event.rawName as string) || event.title || "";
            const currentName = personalized.renames[subjectId] ?? abbreviation;
            actions.push(
              {
                label: t("untis.personalize.rename"),
                onPress: () =>
                  setRenameModal({
                    visible: true,
                    subjectId,
                    current: currentName,
                  }),
              },
              {
                label: t("untis.personalize.hide"),
                destructive: true,
                onPress: () => {
                  persistPersonalized({
                    ...personalized,
                    hiddenSubjectIds: Array.from(
                      new Set([...personalized.hiddenSubjectIds, subjectId]),
                    ),
                  });
                },
              },
            );
          }
        }
      }

      setLecturePopup({
        title,
        time: `${start} - ${end}`,
        location: location || undefined,
        lecturers:
          typeof event.lecturers === "string" && event.lecturers
            ? event.lecturers
            : undefined,
        actions,
      });
    },
    [isEditing, personalized, persistPersonalized, removeCustomCourse, t],
  );

  const handlePressEmpty = useCallback(
    (date: Date) => {
      if (!isEditing || !personalized) {
        return;
      }
      if (Date.now() - lastEventPressRef.current < 250) {
        return;
      }
      const slot = slotFromDate(date);
      setAddModal({
        visible: true,
        day: slot.day,
        start: slot.start,
        end: slot.end,
        firstMonday: getMonday(date),
      });
    },
    [isEditing, personalized],
  );

  // 1. Show loading state if still fetching data
  if (personalizedLoading) {
    return (
      <View style={[styles.loadingContainer, styles.container]}>
        <ActivityIndicator size="large" color={colors.primary} />
      </View>
    );
  }

  // 2. Safe early return AFTER loading is complete
  if (!classId || !personalized) {
    // Calendar was deleted or not found — go back to course selection
    return <Redirect href="/untis" />;
  }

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
        }) => {
          const visibleEvents = buildPersonalizedEvents(events, personalized);

          return (
            <TimetableView
              courseName={displayName}
              events={visibleEvents}
              loading={isLoading || personalizedLoading}
              pivotDate={pivotDate}
              onDateChanged={onDateChanged}
              onChangeCourse={() => router.push("/untis")}
              onRefresh={refetch}
              onPressEvent={handlePressEvent}
              onPressEmpty={handlePressEmpty}
              moreActions={[
                {
                  label: t("untis.personalize.rename_pc_title"),
                  icon: "create-outline",
                  onPress: () =>
                    setRenamePcModal({
                      visible: true,
                      current: personalized.name,
                    }),
                },
                {
                  label: t("untis.personalize.reset"),
                  icon: "arrow-undo-outline",
                  onPress: handleResetPC,
                },
                {
                  label: t("untis.personalize.delete"),
                  icon: "trash-outline",
                  onPress: handleDeletePC,
                  destructive: true,
                },
              ]}
              onToggleEdit={handleToggleEdit}
              editing={isEditing && !!personalized}
            />
          );
        }}
      />

      <LectureDetailModal
        visible={lecturePopup !== null}
        title={lecturePopup?.title ?? ""}
        time={lecturePopup?.time ?? ""}
        location={lecturePopup?.location}
        lecturers={lecturePopup?.lecturers}
        actions={lecturePopup?.actions}
        closeLabel={t("untis.personalize.close")}
        onClose={() => setLecturePopup(null)}
      />

      <TextPromptModal
        visible={renameModal.visible}
        title={t("untis.personalize.rename_title")}
        message={t("untis.personalize.rename_message")}
        initialValue={renameModal.current}
        placeholder={t("untis.personalize.rename_placeholder")}
        submitLabel={t("untis.personalize.save")}
        onSubmit={handleRenameSubjectSubmit}
        onCancel={() =>
          setRenameModal({ visible: false, subjectId: 0, current: "" })
        }
      />

      <TextPromptModal
        visible={renamePcModal.visible}
        title={t("untis.personalize.rename_pc_title")}
        initialValue={renamePcModal.current}
        placeholder={t("untis.personalize.rename_pc_placeholder")}
        submitLabel={t("untis.personalize.save")}
        onSubmit={handleRenamePcSubmit}
        onCancel={() => setRenamePcModal({ visible: false, current: "" })}
      />

      <AddSubjectModal
        visible={addModal.visible}
        initialDay={addModal.day}
        initialStart={addModal.start}
        initialEnd={addModal.end}
        onSubmit={handleAddSubmit}
        onCancel={() => setAddModal({ ...addModal, visible: false })}
      />
    </View>
  );
}

function mondayPlusDay(monday: Date, dayOfWeek: number): Date {
  const d = new Date(monday);
  d.setDate(monday.getDate() + (dayOfWeek - 1));
  d.setHours(0, 0, 0, 0);
  return d;
}

function slotFromDate(date: Date): { day: number; start: string; end: string } {
  const jsDay = date.getDay();
  const day = jsDay === 0 ? 7 : jsDay;
  const pad = (n: number) => String(n).padStart(2, "0");
  const start = `${pad(date.getHours())}:${pad(date.getMinutes())}`;
  const endDate = new Date(date.getTime() + 90 * 60 * 1000);
  const end = `${pad(endDate.getHours())}:${pad(endDate.getMinutes())}`;
  return { day, start, end };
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
