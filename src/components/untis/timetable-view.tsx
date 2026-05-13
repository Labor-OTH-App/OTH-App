import { useAppTheme } from "@/contexts/theme-context";
import { FontAwesome6 } from "@expo/vector-icons";
import { getMonday } from "@/utils/untis-helpers";
import {
  CalendarBody,
  CalendarContainer,
  CalendarHeader,
  OnEventResponse,
} from "@howljs/calendar-kit";
import React, { useCallback, useRef } from "react";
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
  onResetPC?: () => void;
  onDeletePC?: () => void;
  onToggleEdit?: () => void;
  editing?: boolean;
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
  onResetPC,
  onDeletePC,
  onToggleEdit,
  editing,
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
  // calendar-kit v2 passes { date: string } here; some versions pass the string itself.
  const handlePressBackground = (arg: any) => {
    if (!onPressEmpty) return;
    const raw =
      arg && typeof arg === "object" && "date" in arg ? arg.date : arg;
    const parsed = raw instanceof Date ? raw : new Date(raw);
    if (parsed instanceof Date && !isNaN(parsed.getTime())) {
      onPressEmpty(parsed);
    }
  };

  // Raw native touch tracking — bypasses RNGH/reanimated entirely so empty-slot
  // taps still fire the Add modal even when calendar-kit's gestures are broken.
  const touchStartRef = useRef<{ x: number; y: number; time: number } | null>(
    null,
  );
  // Wrapper bounds in screen coords, used to translate pageX/Y into a calendar slot.
  const wrapperRef = useRef<View | null>(null);
  const boundsRef = useRef<{ pageX: number; pageY: number; w: number; h: number } | null>(
    null,
  );
  // Monday of the currently visible week (kept in sync with onDateChanged).
  const visibleMondayRef = useRef<Date>(getMonday(pivotDate));

  // Approximate calendar-kit layout — these are the defaults; small drift is OK.
  const TIME_AXIS_W = 60;
  const HEADER_H = 60;
  const HOURS_VISIBLE = 21 - 8; // start 08:00, end 21:00

  // Updates the wrapper's screen-relative bounds (called on layout/measure).
  const measureBounds = useCallback(() => {
    wrapperRef.current?.measureInWindow((pageX, pageY, w, h) => {
      boundsRef.current = { pageX, pageY, w, h };
    });
  }, []);

  // Records where a touch begins so we can tell taps apart from scrolls.
  const handleTouchStart = (e: any) => {
    const t = e.nativeEvent.touches?.[0] ?? e.nativeEvent;
    touchStartRef.current = {
      x: t.pageX,
      y: t.pageY,
      time: Date.now(),
    };
  };

  // Builds a Date for the slot the user tapped (floored to the hour).
  const dateFromTouch = (pageX: number, pageY: number): Date | null => {
    const b = boundsRef.current;
    if (!b) return null;
    const localX = pageX - b.pageX - TIME_AXIS_W;
    const localY = pageY - b.pageY - HEADER_H;
    if (localX < 0 || localY < 0) return null;
    const dayWidth = (b.w - TIME_AXIS_W) / 7;
    const hourHeight = (b.h - HEADER_H) / HOURS_VISIBLE;
    if (dayWidth <= 0 || hourHeight <= 0) return null;
    const dayIndex = Math.max(0, Math.min(6, Math.floor(localX / dayWidth)));
    const hourOffset = Math.max(
      0,
      Math.min(HOURS_VISIBLE - 1, Math.floor(localY / hourHeight)),
    );
    const out = new Date(visibleMondayRef.current);
    out.setDate(out.getDate() + dayIndex);
    out.setHours(8 + hourOffset, 0, 0, 0);
    return out;
  };

  // On release, if the touch barely moved, treat it as a tap (short OR long press).
  const handleTouchEnd = (e: any) => {
    const start = touchStartRef.current;
    touchStartRef.current = null;
    if (!start || !onPressEmpty) return;
    const t =
      e.nativeEvent.changedTouches?.[0] ?? e.nativeEvent.touches?.[0] ?? e.nativeEvent;
    const dx = Math.abs(t.pageX - start.x);
    const dy = Math.abs(t.pageY - start.y);
    if (dx < 10 && dy < 10) {
      const tapped = dateFromTouch(t.pageX, t.pageY) ?? new Date();
      onPressEmpty(tapped);
    }
  };

  // Forwards date changes to the parent and tracks the visible week locally.
  const handleDateChangedInternal = (dateStr: string) => {
    const d = new Date(dateStr);
    if (!isNaN(d.getTime())) visibleMondayRef.current = getMonday(d);
    onDateChanged(dateStr);
  };

  return (
    <>
      <View style={styles.header}>
        <Pressable onPress={onChangeCourse} style={styles.courseButton}>
          <Text style={styles.courseHeaderText}>
            {courseName || t("untis.courseSelection.select_course")}
          </Text>
        </Pressable>
        {onDeletePC && (
          <Pressable style={styles.navDangerButton} onPress={onDeletePC}>
            <Text style={styles.navButtonText}>✕</Text>
          </Pressable>
        )}
        {onResetPC && (
          <Pressable style={styles.navResetButton} onPress={onResetPC}>
            <FontAwesome6 name="repeat" size={18} color="#fff" />
          </Pressable>
        )}
        {onToggleEdit && (
          <Pressable
            style={editing ? styles.navEditActiveButton : styles.navButton}
            onPress={onToggleEdit}
          >
            <Text style={styles.navButtonText}>{editing ? "✓" : "✎"}</Text>
          </Pressable>
        )}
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
        <View
          ref={wrapperRef}
          style={styles.calendarTapWrapper}
          onLayout={measureBounds}
          onTouchStart={handleTouchStart}
          onTouchEnd={handleTouchEnd}
        >
        <CalendarContainer
          ref={calendarRef}
          numberOfDays={7}
          firstDay={1}
          scrollByDay={false}
          initialDate={pivotDate.toISOString().split("T")[0]}
          start={8 * 60}
          end={21 * 60}
          events={events}
          onDateChanged={handleDateChangedInternal}
          onPressEvent={handlePressEvent}
          onPressBackground={handlePressBackground}
          onLongPressBackground={handlePressBackground}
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
        </View>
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
    calendarTapWrapper: {
      flex: 1,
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
    navDangerButton: {
      width: 36,
      height: 36,
      borderRadius: 8,
      backgroundColor: "#E57373",
      alignItems: "center",
      justifyContent: "center",
    },
    navResetButton: {
      width: 36,
      height: 36,
      borderRadius: 8,
      backgroundColor: "#F0A030",
      alignItems: "center",
      justifyContent: "center",
    },
    navEditActiveButton: {
      width: 36,
      height: 36,
      borderRadius: 8,
      backgroundColor: "#3FAE6A",
      alignItems: "center",
      justifyContent: "center",
    },
    navButtonText: {
      color: "#fff",
      fontSize: 20,
      fontWeight: "600",
    },
  });
