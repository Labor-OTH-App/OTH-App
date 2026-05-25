import { FontSize, FontWeight, Radius, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import i18n, { setAppLanguage } from "@/i18n";
import React from "react";
import { useTranslation } from "react-i18next";
import { Pressable, StyleSheet, Text, View } from "react-native";
import { SectionHeader, SettingsCard } from "./shared";

const LANGUAGES = [
  { code: "de", label: "Deutsch", flag: "🇩🇪" },
  { code: "en", label: "English", flag: "🇬🇧" },
];

export function LanguageSection() {
  const { colors } = useAppTheme();
  const { t } = useTranslation();

  return (
    <>
      <SectionHeader label={t("settings.language.title")} />
      <SettingsCard>
        <View style={s.row}>
          {LANGUAGES.map((lang, idx) => (
            <Pressable
              key={lang.code}
              onPress={() => setAppLanguage(lang.code)}
              style={[
                s.chip,
                {
                  backgroundColor:
                    i18n.language === lang.code
                      ? colors.primary
                      : colors.surface,
                  borderColor:
                    i18n.language === lang.code
                      ? colors.primary
                      : colors.border,
                },
                idx === 0 && s.chipEdge,
                idx === LANGUAGES.length - 1 && s.chipEdge,
              ]}
            >
              <Text style={s.flag}>{lang.flag}</Text>
              <Text
                style={[
                  s.chipText,
                  { color: i18n.language === lang.code ? "#fff" : colors.text },
                ]}
              >
                {lang.label}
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
  flag: { fontSize: 18 },
  chipText: {
    fontSize: FontSize.sm,
    fontWeight: FontWeight.semibold,
  },
});
