import { Radius } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { getMonday, parseIsoDate, toIsoDate } from "@/utils/untis-helpers";
import { writeICSFileFromEvents } from "@/utils/untis-ics";
import { Feather } from "@expo/vector-icons";
import type {
  CalendarKitHandle,
  DateOrDateTime,
  OnEventResponse,
} from "@howljs/calendar-kit";
import {
  CalendarBody,
  CalendarContainer,
  CalendarHeader,
} from "@howljs/calendar-kit";
import { forwardRef, useCallback, useRef, type ComponentRef } from "react";
import { useTranslation } from "react-i18next";
import type { GestureResponderEvent } from "react-native";
import {
  ActivityIndicator,
  Pressable,
  StyleSheet,
  Text,
  View,
} from "react-native";

export type CalendarEvent = {
  id: string;
  title: string;
  fullTitle: string;
  start: { dateTime: string };
  end: { dateTime: string };
  location: string;
  activityType?: string;
  color: string;
};

export type TimetableViewProps = {
  courseName: string;
  events: CalendarEvent[];
  loading: boolean;
  pivotDate: Date;
  onDateChanged: (date: string) => void;
  onChangeCourse: () => void;
  onRefresh: () => void;
  onPressEvent: (event: OnEventResponse) => void;
  onPressEmpty: (date: Date) => void;
  onMorePC?: () => void;
  onToggleEdit: () => void;
  editing: boolean;
};

export const TimetableView = forwardRef<CalendarKitHandle, TimetableViewProps>(
  function TimetableViewDisplay(
    {
      courseName,
      events,
      loading,
      pivotDate,
      onDateChanged,
      onChangeCourse,
      onRefresh,
      onPressEvent,
      onPressEmpty,
      onMorePC,
      onToggleEdit,
      editing,
    },
    calendarRef,
  ) {
    const { colors } = useAppTheme();
    const styles = createStyles(colors);
    const { t } = useTranslation();

    // Forwards a tap on an empty calendar slot to the parent (used to add a subject).
    // calendar-kit v2 passes { date: string } here; some versions pass the string itself.
    const handlePressBackground = (arg: DateOrDateTime) => {
      const raw = arg.date ?? arg;
      const parsed = raw instanceof Date ? raw : new Date(raw.toString());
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
    const wrapperRef = useRef<ComponentRef<typeof View> | null>(null);
    const boundsRef = useRef<{
      pageX: number;
      pageY: number;
      w: number;
      h: number;
    } | null>(null);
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
    const handleTouchStart = (e: GestureResponderEvent) => {
      const t = e.nativeEvent.touches[0] ?? e.nativeEvent;
      touchStartRef.current = {
        x: t.pageX,
        y: t.pageY,
        time: Date.now(),
      };
    };

    // Builds a Date for the slot the user tapped (floored to the hour).
    const dateFromTouch = (pageX: number, pageY: number): Date | null => {
      const b = boundsRef.current;
      if (!b) {
        return null;
      }
      const localX = pageX - b.pageX - TIME_AXIS_W;
      const localY = pageY - b.pageY - HEADER_H;
      if (localX < 0 || localY < 0) {
        return null;
      }
      const dayWidth = (b.w - TIME_AXIS_W) / 7;
      const hourHeight = (b.h - HEADER_H) / HOURS_VISIBLE;
      if (dayWidth <= 0 || hourHeight <= 0) {
        return null;
      }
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
    const handleTouchEnd = (e: GestureResponderEvent) => {
      const start = touchStartRef.current;
      touchStartRef.current = null;
      if (!start) {
        return;
      }
      const t =
        e.nativeEvent.changedTouches[0] ??
        e.nativeEvent.touches[0] ??
        e.nativeEvent;
      const dx = Math.abs(t.pageX - start.x);
      const dy = Math.abs(t.pageY - start.y);
      if (dx < 10 && dy < 10) {
        const tapped = dateFromTouch(t.pageX, t.pageY) ?? new Date();
        onPressEmpty(tapped);
      }
    };

    // Forwards date changes to the parent and tracks the visible week locally.
    const handleDateChangedInternal = (dateStr: string) => {
      const d = parseIsoDate(dateStr);
      if (!isNaN(d.getTime())) {
        visibleMondayRef.current = getMonday(d);
      }
      onDateChanged(dateStr);
    };

    const exportIcs = async () => {
      await writeICSFileFromEvents(courseName, {
        events,
        header: { calName: courseName },
      });
    };

    return (
      <>
        <View style={styles.header}>
          {events.length > 0 && <ExportICSButton onPress={exportIcs} />}
          <Pressable onPress={onChangeCourse} style={styles.courseButton}>
            <Text style={styles.courseHeaderText}>
              {courseName || t("untis.courseSelection.select_course")}
            </Text>
          </Pressable>
          {onMorePC && (
            <Pressable style={styles.navButton} onPress={onMorePC}>
              <Text style={styles.navButtonText}>⋯</Text>
            </Pressable>
          )}
          <Pressable
            style={editing ? styles.navEditActiveButton : styles.navButton}
            onPress={onToggleEdit}
          >
            <Text style={styles.navButtonText}>{editing ? "✓" : "✎"}</Text>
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
              initialDate={toIsoDate(pivotDate)}
              start={8 * 60}
              end={21 * 60}
              events={events}
              onDateChanged={handleDateChangedInternal}
              onPressEvent={onPressEvent}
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
  },
);

type ExportICSButtonProps = { onPress: () => void };
function ExportICSButton({ onPress, ...rest }: ExportICSButtonProps) {
  const { colors } = useAppTheme();
  return (
    <Pressable onPress={onPress} {...rest}>
      <Feather name="download" size={24} color={colors.primary} />
    </Pressable>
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
      borderRadius: Radius.sm,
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
