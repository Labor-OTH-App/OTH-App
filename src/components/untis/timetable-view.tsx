import { useAppTheme } from "@/contexts/theme-context";
import {
  CalendarBody,
  CalendarContainer,
  CalendarHeader,
  OnEventResponse,
} from "@howljs/calendar-kit";
import React from "react";
import { useTranslation } from "react-i18next";
import {
  ActivityIndicator,
  Alert,
  Pressable,
  StyleSheet,
  Text,
  View,
} from "react-native";

interface CalendarEvent {
  id: string;
  title: string;
  fullTitle: string;
  start: { dateTime: string };
  end: { dateTime: string };
  location: string;
  activityType?: string;
  color: string;
}

interface TimetableViewProps {
  courseName: string;
  events: CalendarEvent[];
  loading: boolean;
  pivotDate: Date;
  calendarRef: React.RefObject<any>;
  onDateChanged: (date: string) => void;
  onChangeCourse: () => void;
  onRefresh: () => void;
  onPressEvent?: (event: any) => void;
  onPressEmpty?: (date: Date) => void;
}

export function TimetableView({
  courseName,
  events,
  loading,
  pivotDate,
  calendarRef,
  onDateChanged,
  onChangeCourse,
  onRefresh,
  onPressEvent,
  onPressEmpty,
}: TimetableViewProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();

  // Default popup when the parent doesn't override it: just shows time and location.
  const handlePressEvent = (event: OnEventResponse) => {
    if (onPressEvent) {
      onPressEvent(event);
      return;
    }
    const calEvent = event as unknown as CalendarEvent;
    const startDate = new Date(calEvent.start.dateTime);
    const endDate = new Date(calEvent.end.dateTime);
    const start = startDate.toLocaleTimeString([], {
      hour: "2-digit",
      minute: "2-digit",
    });
    const end = endDate.toLocaleTimeString([], {
      hour: "2-digit",
      minute: "2-digit",
    });

    const parts: string[] = [];
    parts.push(`🕐 ${start} - ${end}`);

    if (calEvent.location) {
      parts.push(`📍 ${calEvent.location}`);
    }

    Alert.alert(calEvent.fullTitle || calEvent.title, parts.join("\n"));
  };

  // Forwards a tap on an empty calendar slot to the parent (used to add a subject).
  const handlePressBackground = (date: any) => {
    if (!onPressEmpty) return;
    const parsed = typeof date === "string" ? new Date(date) : date;
    if (parsed instanceof Date && !isNaN(parsed.getTime())) {
      onPressEmpty(parsed);
    }
  };

  return (
    <>
      <View style={styles.header}>
        <Pressable onPress={onChangeCourse} style={styles.courseButton}>
          <Text style={styles.courseHeaderText}>
            {courseName || t("untis.courseSelection.select_course")}
          </Text>
        </Pressable>
        <Pressable style={styles.navButton} onPress={onRefresh}>
          <Text style={styles.navButtonText}>↻</Text>
        </Pressable>
      </View>

      {loading ? (
        <ActivityIndicator
          size="large"
          color={colors.primary}
          style={{ marginTop: 20 }}
        />
      ) : (
        <CalendarContainer
          ref={calendarRef}
          numberOfDays={7}
          firstDay={1}
          scrollByDay={false}
          initialDate={pivotDate.toISOString().split("T")[0]}
          start={8 * 60}
          end={21 * 60}
          events={events}
          onDateChanged={onDateChanged}
          onPressEvent={handlePressEvent}
          onPressBackground={handlePressBackground}
          theme={{
            colors: {
              primary: colors.primary,
              onPrimary: "#fff",
              background: colors.background,
              onBackground: colors.text,
              border: colors.border,
              text: colors.text,
              surface: colors.surface,
            },
          }}
        >
          <CalendarHeader />
          <CalendarBody />
        </CalendarContainer>
      )}
    </>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    header: {
      flexDirection: "row",
      justifyContent: "center",
      alignItems: "center",
      padding: 12,
      backgroundColor: colors.surface,
      gap: 8,
    },
    courseButton: {
      flex: 1,
      alignItems: "center",
    },
    courseHeaderText: {
      fontSize: 14,
      fontWeight: "600",
      color: colors.primary,
      textDecorationLine: "underline",
    },
    navButton: {
      width: 36,
      height: 36,
      borderRadius: 8,
      backgroundColor: colors.primary,
      alignItems: "center",
      justifyContent: "center",
    },
    navButtonText: {
      color: "#fff",
      fontSize: 20,
      fontWeight: "600",
    },
  });
