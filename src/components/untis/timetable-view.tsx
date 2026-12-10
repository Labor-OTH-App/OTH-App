import { IconButton } from "@/components/ui/shared";
import { LectureEvent } from "@/components/untis/lecture-event";
import {
  ActionSheetModal,
  type ActionSheetItem,
} from "@/components/untis/personalized-modals";
import { FontSize, FontWeight, Radius, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import de from "@/locales/de.json";
import en from "@/locales/en.json";
import { getMonday, parseIsoDate, toIsoDate } from "@/utils/untis-helpers";
import { writeICSFileFromEvents } from "@/utils/untis-ics";
import type {
  CalendarKitHandle,
  DateOrDateTime,
  OnEventResponse,
  PackedEvent,
} from "@howljs/calendar-kit";
import {
  CalendarBody,
  CalendarContainer,
  CalendarHeader,
} from "@howljs/calendar-kit";
import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import {
  forwardRef,
  useCallback,
  useRef,
  useState,
  type ComponentRef,
} from "react";
import { useTranslation } from "react-i18next";
import type { GestureResponderEvent } from "react-native";
import {
  ActivityIndicator,
  Pressable,
  StyleSheet,
  Text,
  View,
} from "react-native";

function shortWeekdays(days: {
  sun: string;
  mon: string;
  tue: string;
  wed: string;
  thu: string;
  fri: string;
  sat: string;
}) {
  return [days.sun, days.mon, days.tue, days.wed, days.thu, days.fri, days.sat];
}

// Sunday is index 0. Both languages are passed in up front because the
// calendar reads this map once, then switches with the locale prop.
const CALENDAR_LOCALES = {
  en: {
    weekDayShort: shortWeekdays(en.untis.personalize.days),
    meridiem: { ante: "am", post: "pm" },
    more: en.untis.calendar.more,
  },
  de: {
    weekDayShort: shortWeekdays(de.untis.personalize.days),
    meridiem: { ante: "vorm.", post: "nachm." },
    more: de.untis.calendar.more,
  },
};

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
  moreActions?: ActionSheetItem[];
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
      moreActions,
      onToggleEdit,
      editing,
    },
    calendarRef,
  ) {
    const { colors } = useAppTheme();
    const styles = createStyles(colors);
    const { t, i18n } = useTranslation();
    const router = useRouter();
    const [menuVisible, setMenuVisible] = useState(false);
    const calendarLocale = i18n.language.toLowerCase().startsWith("de")
      ? "de"
      : "en";

    const renderEvent = useCallback((event: PackedEvent) => {
      const { location, lecturers } = event;
      return (
        <LectureEvent
          title={event.title}
          location={typeof location === "string" ? location : undefined}
          lecturers={typeof lecturers === "string" ? lecturers : undefined}
          color={event.color}
          start={event.start}
          end={event.end}
        />
      );
    }, []);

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
          <View style={styles.titleBlock}>
            <Text style={styles.pageTitle}>{t("untis.view.stundenplan")}</Text>
            <Pressable
              onPress={onChangeCourse}
              hitSlop={8}
              accessibilityRole="button"
              accessibilityLabel={t("untis.courseSelection.change_course", {
                name: courseName || t("untis.courseSelection.select_course"),
              })}
              style={({ pressed }) => [
                styles.courseButton,
                pressed && styles.courseButtonPressed,
              ]}
            >
              <Text style={styles.courseSubtitle} numberOfLines={1}>
                {courseName || t("untis.courseSelection.select_course")}
              </Text>
              <Ionicons
                name="chevron-down"
                size={14}
                color={colors.textTertiary}
              />
            </Pressable>
          </View>
          {editing ? (
            <View style={styles.headerActions}>
              <IconButton
                name="checkmark"
                active
                onPress={onToggleEdit}
                accessibilityLabel={t("untis.personalize.save")}
              />
            </View>
          ) : (
            <View style={styles.headerActions}>
              <IconButton
                name="ellipsis-horizontal"
                onPress={() => setMenuVisible(true)}
                accessibilityLabel={t("untis.menu.more")}
              />
              <IconButton
                name="business-outline"
                onPress={() => router.push("/untis/room")}
                accessibilityLabel={t("untis.view.raumsuche")}
              />
            </View>
          )}
        </View>

        <ActionSheetModal
          visible={menuVisible}
          title={courseName || t("untis.view.stundenplan")}
          actions={[
            {
              label: t("untis.menu.refresh"),
              icon: "refresh-outline",
              onPress: onRefresh,
            },
            ...(events.length > 0
              ? [
                  {
                    label: t("untis.menu.export"),
                    icon: "download-outline",
                    onPress: () => void exportIcs(),
                  },
                ]
              : []),
            {
              label: t("untis.menu.edit"),
              icon: "pencil-outline",
              onPress: onToggleEdit,
            },
            ...(moreActions ?? []),
          ]}
          cancelLabel={t("untis.personalize.cancel")}
          onCancel={() => setMenuVisible(false)}
        />

        {loading ? (
          <ActivityIndicator
            size="large"
            color={colors.primary}
            style={{ marginTop: Spacing.lg }}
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
              locale={calendarLocale}
              initialLocales={CALENDAR_LOCALES}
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
                eventContainerStyle: {
                  borderRadius: Radius.sm,
                  overflow: "hidden",
                },
              }}
            >
              <CalendarHeader />
              <CalendarBody renderEvent={renderEvent} />
            </CalendarContainer>
          </View>
        )}
      </>
    );
  },
);

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    header: {
      flexDirection: "row",
      alignItems: "flex-start",
      justifyContent: "space-between",
      paddingHorizontal: Spacing.base,
      paddingTop: Spacing.md,
      paddingBottom: Spacing.base,
      backgroundColor: colors.background,
    },
    titleBlock: {
      flex: 1,
      paddingRight: Spacing.sm,
    },
    pageTitle: {
      fontSize: FontSize.xxl,
      fontWeight: FontWeight.bold,
      color: colors.text,
      lineHeight: 32,
    },
    courseButton: {
      flexDirection: "row",
      alignItems: "center",
      alignSelf: "flex-start",
      maxWidth: "100%",
      gap: Spacing.xs,
      marginTop: Spacing.xs,
      paddingHorizontal: Spacing.sm,
      paddingVertical: 2,
      borderRadius: Radius.full,
      backgroundColor: colors.surface,
    },
    courseButtonPressed: {
      opacity: 0.6,
    },
    courseSubtitle: {
      flexShrink: 1,
      fontSize: FontSize.sm,
      fontWeight: FontWeight.medium,
      color: colors.text,
    },
    headerActions: {
      flexDirection: "row",
      alignItems: "center",
      gap: Spacing.sm,
      marginTop: 4,
    },
    calendarTapWrapper: {
      flex: 1,
    },
  });
