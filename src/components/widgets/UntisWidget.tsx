import { FontSize, FontWeight, Radius, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { localizeTime } from "@/utils/untis-helpers";
import { useCurrentLesson, useUntisTargetRoute } from "@/utils/untis-timetable";
import { Ionicons } from "@expo/vector-icons";
import React from "react";
import { useTranslation } from "react-i18next";
import { StyleSheet, Text, View } from "react-native";
import { SkeletonBlock } from "./SkeletonRow";
import { WidgetShell } from "./WidgetShell";

type UntisWidgetProps = {
  editMode?: boolean;
  dragHandle?: React.ReactNode;
};

export function UntisWidget({ editMode, dragHandle }: UntisWidgetProps) {
  const { colors } = useAppTheme();
  const { t, i18n } = useTranslation();
  const result = useCurrentLesson();
  const targetRoute = useUntisTargetRoute();

  const loading = result === null;

  // Hidden when no credentials/course set up
  if (!loading && result.type === "no_credentials") {
    return null;
  }

  const isError = !loading && result.type === "error";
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
      targetRoute={targetRoute}
      editMode={editMode}
      dragHandle={dragHandle}
      isQuickLink={isError}
      quickLinkLabel={t("widgets.open_full")}
    >
      {loading ? (
        <SkeletonBlock />
      ) : result.type === "lesson" ? (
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
            {localizeTime(result.lesson.startTime, i18n.language)} –{" "}
            {localizeTime(result.lesson.endTime, i18n.language)}
          </Text>
        </View>
      ) : result.type === "free" ? (
        <View style={s.freeRow}>
          <Ionicons
            name="checkmark-circle-outline"
            size={18}
            color={colors.success}
          />
          <Text style={s.freeText}>{t("widgets.untis.no_more_today")}</Text>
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
