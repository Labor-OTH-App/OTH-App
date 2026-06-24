import { Radius, Spacing, FontSize, FontWeight } from "@/constants/design";
import type { ColorSchemePreference } from "@/contexts/theme-context";
import { useAppTheme } from "@/contexts/theme-context";
import { Ionicons } from "@expo/vector-icons";
import React from "react";
import { useTranslation } from "react-i18next";
import { Pressable, StyleSheet, Text, View } from "react-native";
import { SectionHeader, SettingsCard } from "./shared";

const APPEARANCE_OPTIONS: {
  key: string;
  value: ColorSchemePreference;
  icon: string;
}[] = [
  {
    key: "appearance.options.system",
    value: "system",
    icon: "phone-portrait-outline",
  },
  { key: "appearance.options.light", value: "light", icon: "sunny-outline" },
  { key: "appearance.options.dark", value: "dark", icon: "moon-outline" },
];

export function AppearanceSection() {
  const { colors, colorSchemePreference, setColorSchemePreference } =
    useAppTheme();
  const { t } = useTranslation();

  return (
    <>
      <SectionHeader label={t("appearance.title")} />
      <SettingsCard>
        <View style={s.row}>
          {APPEARANCE_OPTIONS.map((opt, idx) => (
            <Pressable
              key={opt.value}
              onPress={() => setColorSchemePreference(opt.value)}
              style={[
                s.chip,
                {
                  backgroundColor:
                    colorSchemePreference === opt.value
                      ? colors.primary
                      : colors.surface,
                  borderColor:
                    colorSchemePreference === opt.value
                      ? colors.primary
                      : colors.border,
                },
                idx === 0 && s.chipEdge,
                idx === APPEARANCE_OPTIONS.length - 1 && s.chipEdge,
              ]}
            >
              <Ionicons
                name={opt.icon as never}
                size={16}
                color={
                  colorSchemePreference === opt.value ? "#fff" : colors.text
                }
              />
              <Text
                style={[
                  s.chipText,
                  {
                    color:
                      colorSchemePreference === opt.value
                        ? "#fff"
                        : colors.text,
                  },
                ]}
              >
                {t(opt.key)}
              </Text>
            </Pressable>
          ))}
        </View>
      </SettingsCard>
    </>
  );
}

const s = StyleSheet.create({
  row: {
    flexDirection: "row",
    padding: Spacing.sm,
    gap: Spacing.xs,
  },
  chip: {
    flex: 1,
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "center",
    gap: Spacing.xs,
    paddingVertical: Spacing.sm + 2,
    borderRadius: Radius.md,
    borderWidth: StyleSheet.hairlineWidth,
  },
  chipEdge: { borderRadius: Radius.md },
  chipText: {
    fontSize: FontSize.sm,
    fontWeight: FontWeight.semibold,
  },
});
