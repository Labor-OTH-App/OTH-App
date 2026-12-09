import { FontSize, FontWeight, Radius, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { useBusData } from "@/services/bus-service";
import { Ionicons } from "@expo/vector-icons";
import React from "react";
import { StyleSheet, Text, View } from "react-native";
import { useTranslation } from "react-i18next";
import { SkeletonBlock } from "./SkeletonRow";
import { WidgetShell } from "./WidgetShell";

type BusWidgetProps = {
  editMode?: boolean;
  dragHandle?: React.ReactNode;
};

export function BusWidget({ editMode, dragHandle }: BusWidgetProps) {
  const { colors } = useAppTheme();
  const { t } = useTranslation();
  const { data, loading } = useBusData();

  const isError = !loading && (!data || data.type === "error");

  const s = styles(colors);

  return (
    <WidgetShell
      title={t("tabs.bus")}
      icon={
        <Ionicons name="bus-outline" size={18} color={colors.textSecondary} />
      }
      targetRoute="/bus"
      editMode={editMode}
      dragHandle={dragHandle}
      isQuickLink={isError}
      quickLinkLabel={t("widgets.open_full")}
    >
      {loading ? (
        <SkeletonBlock />
      ) : data?.type === "departures" ? (
        <>
          {data.departures.slice(0, 4).map((dep, idx) => (
            <View key={idx} style={s.row}>
              <View style={s.lineBadge}>
                <Text style={s.lineText}>{dep.line}</Text>
              </View>
              <Text style={s.direction} numberOfLines={1}>
                {dep.direction}
              </Text>
              <View style={s.timeCol}>
                {dep.delay !== 0 && (
                  <Text
                    style={[
                      s.delay,
                      { color: dep.delay > 0 ? colors.error : colors.success },
                    ]}
                  >
                    {dep.delay > 0 ? `+${dep.delay}` : dep.delay} min
                  </Text>
                )}
                <Text style={s.countdown}>
                  {dep.countdown === 0
                    ? t("widgets.bus.now")
                    : `${dep.countdown} min`}
                </Text>
              </View>
            </View>
          ))}
        </>
      ) : null}
    </WidgetShell>
  );
}

const styles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    row: {
      flexDirection: "row",
      alignItems: "center",
      paddingVertical: Spacing.sm,
      borderBottomWidth: StyleSheet.hairlineWidth,
      borderBottomColor: colors.border,
      gap: Spacing.sm,
    },
    lineBadge: {
      minWidth: 36,
      paddingHorizontal: 6,
      paddingVertical: 3,
      borderRadius: Radius.sm,
      backgroundColor: colors.primary,
      alignItems: "center",
    },
    lineText: {
      fontSize: FontSize.sm,
      fontWeight: FontWeight.bold,
      color: "#fff",
    },
    direction: {
      flex: 1,
      fontSize: FontSize.sm,
      color: colors.text,
    },
    timeCol: {
      alignItems: "flex-end",
    },
    countdown: {
      fontSize: FontSize.sm,
      fontWeight: FontWeight.semibold,
      color: colors.text,
    },
    delay: {
      fontSize: FontSize.xs,
    },
  });
