import { FontSize, FontWeight, Radius, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { WebUntisClient } from "@/services/webuntis-client";
import {
  formatDateToUntis,
  formatTimeForDisplay,
  getMonday,
} from "@/utils/untis-helpers";
import { loadCoursePrefs, loadCredentials } from "@/utils/untis-storage";
import { Ionicons } from "@expo/vector-icons";
import React, { useCallback, useEffect, useRef, useState } from "react";
import { useTranslation } from "react-i18next";
import { StyleSheet, Text, View } from "react-native";
import { SkeletonBlock } from "./SkeletonRow";
import { WidgetShell } from "./WidgetShell";

type NextLesson = {
  subject: string;
  room: string;
  startTime: string;
  endTime: string;
  isNow: boolean;
};

type UntisResult =
  | { type: "lesson"; lesson: NextLesson }
  | { type: "free"; message: string }
  | { type: "no_credentials" }
  | { type: "error" };

type UntisWidgetProps = {
  editMode?: boolean;
  dragHandle?: React.ReactNode;
};

export function UntisWidget({ editMode, dragHandle }: UntisWidgetProps) {
  const { colors } = useAppTheme();
  const { t } = useTranslation();
  const [result, setResult] = useState<UntisResult | null>(null);
  const [loading, setLoading] = useState(true);
  const mountedRef = useRef<boolean>(true);

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const creds = await loadCredentials();
      if (!creds) {
        if (mountedRef.current) {
          setResult({ type: "no_credentials" });
          setLoading(false);
        }
        return;
      }

      const prefs = await loadCoursePrefs();
      if (!prefs) {
        if (mountedRef.current) {
          setResult({ type: "error" });
          setLoading(false);
        }
        return;
      }

      const client = new WebUntisClient();
      await client.login(creds.username, creds.password);

      const now = new Date();
      const monday = getMonday(now);
      const startDate = formatDateToUntis(monday);
      const friday = new Date(monday);
      friday.setDate(monday.getDate() + 4);
      const endDate = formatDateToUntis(friday);

      const lessons = await client.getTimetable(
        parseInt(prefs.classId),
        startDate,
        endDate,
      );

      const currentTime = now.getHours() * 100 + now.getMinutes();
      const todayInt = formatDateToUntis(now);

      // Find next or current lesson
      const todayLessons = lessons
        .filter((l) => l.date === todayInt && l.type !== "CANCELLED")
        .sort((a, b) => a.startTime - b.startTime);

      const current = todayLessons.find(
        (l) => l.startTime <= currentTime && l.endTime >= currentTime,
      );
      const next = todayLessons.find((l) => l.startTime > currentTime);
      const target = current ?? next;

      if (!target) {
        if (mountedRef.current) {
          setResult({
            type: "free",
            message: t("widgets.untis.no_more_today"),
          });
          setLoading(false);
        }
        return;
      }

      const subjectName = target.su[0]?.name ?? target.su[0]?.longName ?? "?";
      const roomName = target.ro[0]?.name ?? "";
      const startH = Math.floor(target.startTime / 100);
      const startM = target.startTime % 100;
      const endH = Math.floor(target.endTime / 100);
      const endM = target.endTime % 100;

      if (mountedRef.current) {
        setResult({
          type: "lesson",
          lesson: {
            subject: subjectName,
            room: roomName,
            startTime: formatTimeForDisplay(startH, startM),
            endTime: formatTimeForDisplay(endH, endM),
            isNow: !!current,
          },
        });
        setLoading(false);
      }
    } catch {
      if (mountedRef.current) {
        setResult({ type: "error" });
        setLoading(false);
      }
    }
  }, [t]);

  useEffect(() => {
    mountedRef.current = true;
    void load();
    return () => {
      mountedRef.current = false;
    };
  }, [load]);

  // Hidden when no credentials
  if (!loading && result?.type === "no_credentials") {
    return null;
  }

  const isError = !loading && result?.type === "error";
  const s = styles(colors);

  return (
    <WidgetShell
      title={t("tabs.webuntis")}
      icon={
        <Ionicons
          name="calendar-outline"
          size={18}
          color={colors.textSecondary}
        />
      }
      targetRoute="/untis"
      editMode={editMode}
      dragHandle={dragHandle}
      isQuickLink={isError}
      quickLinkLabel={t("widgets.open_full")}
    >
      {loading ? (
        <SkeletonBlock />
      ) : result?.type === "lesson" ? (
        <View style={s.lessonRow}>
          {result.lesson.isNow && (
            <View style={[s.nowBadge, { backgroundColor: colors.primary }]}>
              <Text style={s.nowText}>{t("widgets.untis.now")}</Text>
            </View>
          )}
          <View style={s.lessonInfo}>
            <Text style={s.subject}>{result.lesson.subject}</Text>
            {result.lesson.room.length > 0 && (
              <View style={s.metaRow}>
                <Ionicons
                  name="location-outline"
                  size={12}
                  color={colors.textSecondary}
                />
                <Text style={s.meta}>{result.lesson.room}</Text>
              </View>
            )}
          </View>
          <Text style={s.time}>
            {result.lesson.startTime} – {result.lesson.endTime}
          </Text>
        </View>
      ) : result?.type === "free" ? (
        <View style={s.freeRow}>
          <Ionicons
            name="checkmark-circle-outline"
            size={18}
            color={colors.success}
          />
          <Text style={s.freeText}>{result.message}</Text>
        </View>
      ) : null}
    </WidgetShell>
  );
}

const styles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    lessonRow: {
      flexDirection: "row",
      alignItems: "center",
      paddingVertical: Spacing.md,
      gap: Spacing.sm,
    },
    nowBadge: {
      paddingHorizontal: Spacing.sm,
      paddingVertical: 3,
      borderRadius: Radius.full,
    },
    nowText: {
      fontSize: FontSize.xs,
      fontWeight: FontWeight.bold,
      color: "#fff",
    },
    lessonInfo: {
      flex: 1,
    },
    subject: {
      fontSize: FontSize.md,
      fontWeight: FontWeight.semibold,
      color: colors.text,
    },
    metaRow: {
      flexDirection: "row",
      alignItems: "center",
      gap: 3,
      marginTop: 2,
    },
    meta: {
      fontSize: FontSize.xs,
      color: colors.textSecondary,
    },
    time: {
      fontSize: FontSize.sm,
      color: colors.textSecondary,
      fontWeight: FontWeight.medium,
    },
    freeRow: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "center",
      gap: Spacing.sm,
      paddingVertical: Spacing.lg,
    },
    freeText: {
      fontSize: FontSize.base,
      color: colors.textSecondary,
    },
  });
