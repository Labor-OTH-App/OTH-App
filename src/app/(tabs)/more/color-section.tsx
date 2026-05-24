import { Spacing } from "@/constants/design";
import { PRIMARY_COLORS, useAppTheme } from "@/contexts/theme-context";
import { Ionicons } from "@expo/vector-icons";
import React from "react";
import { useTranslation } from "react-i18next";
import { Pressable, StyleSheet, View } from "react-native";
import { SectionHeader, SettingsCard } from "./shared";

export function ColorSection() {
  const { colors, colorScheme, primaryColor, setPrimaryColor } = useAppTheme();
  const { t } = useTranslation();

  return (
    <>
      <SectionHeader label={t("primaryColor.title")} />
      <SettingsCard>
        <View style={s.grid}>
          {PRIMARY_COLORS.map((c) => (
            <Pressable
              key={c.value}
              style={[
                s.dot,
                { backgroundColor: c.value },
                primaryColor === c.value && {
                  borderWidth: 3,
                  borderColor: colorScheme === "dark" ? "#fff" : "#000",
                },
              ]}
              onPress={() => setPrimaryColor(c.value)}
            >
              {primaryColor === c.value && (
                <Ionicons name="checkmark" size={18} color="#fff" />
              )}
            </Pressable>
          ))}
        </View>
      </SettingsCard>
    </>
  );
}

const s = StyleSheet.create({
  grid: {
    flexDirection: "row",
    flexWrap: "wrap",
    gap: Spacing.md,
    padding: Spacing.base,
  },
  dot: {
    width: 44,
    height: 44,
    borderRadius: 22,
    alignItems: "center",
    justifyContent: "center",
  },
});
