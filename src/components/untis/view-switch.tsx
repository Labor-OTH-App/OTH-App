import { FontSize, FontWeight, Radius, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import React from "react";
import { useTranslation } from "react-i18next";
import { Pressable, StyleSheet, Text, View } from "react-native";

export type ActiveView = "stundenplan" | "raumsuche";

type ViewSwitchProps = {
  activeView: ActiveView;
  onViewChange: (view: ActiveView) => void;
};

export function ViewSwitch({ activeView, onViewChange }: ViewSwitchProps) {
  const { colors } = useAppTheme();
  const { t } = useTranslation();

  return (
    <View style={[styles.wrap, { backgroundColor: colors.background }]}>
      <View style={[styles.track, { backgroundColor: colors.surface }]}>
        <Segment
          label={t("untis.view.stundenplan")}
          active={activeView === "stundenplan"}
          onPress={() => onViewChange("stundenplan")}
        />
        <Segment
          label={t("untis.view.raumsuche")}
          active={activeView === "raumsuche"}
          onPress={() => onViewChange("raumsuche")}
        />
      </View>
    </View>
  );
}

function Segment({
  label,
  active,
  onPress,
}: {
  label: string;
  active: boolean;
  onPress: () => void;
}) {
  const { colors } = useAppTheme();
  return (
    <Pressable
      onPress={onPress}
      style={({ pressed }) => [
        styles.segment,
        active && { backgroundColor: colors.primary },
        pressed && styles.pressed,
      ]}
    >
      <Text style={[styles.label, { color: active ? "#fff" : colors.text }]}>
        {label}
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  wrap: {
    paddingHorizontal: Spacing.base,
    paddingTop: Spacing.sm,
    paddingBottom: Spacing.sm,
  },
  track: {
    flexDirection: "row",
    borderRadius: Radius.lg,
    padding: Spacing.xs,
  },
  segment: {
    flex: 1,
    paddingVertical: Spacing.sm,
    borderRadius: Radius.md,
    alignItems: "center",
    justifyContent: "center",
  },
  pressed: {
    opacity: 0.9,
  },
  label: {
    fontSize: FontSize.sm,
    fontWeight: FontWeight.semibold,
  },
});
