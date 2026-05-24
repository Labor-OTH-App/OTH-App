import { AboutSection } from "./about-section";
import { AppearanceSection } from "./appearance-section";
import { ColorSection } from "./color-section";
import { CookiesSection } from "./cookies-section";
import { FeaturesSection } from "./features-section";
import { FeedbackSection } from "./feedback-section";
import { LanguageSection } from "./language-section";
import { WebUntisSection } from "./webuntis-section";
import { FontSize, FontWeight, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import React from "react";
import { useTranslation } from "react-i18next";
import { ScrollView, StyleSheet, Text } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";

export default function MoreScreen() {
  const { colors } = useAppTheme();
  const { t } = useTranslation();

  return (
    <SafeAreaView style={[s.safe, { backgroundColor: colors.background }]}>
      <ScrollView
        contentContainerStyle={s.content}
        showsVerticalScrollIndicator={false}
      >
        <Text style={[s.pageTitle, { color: colors.text }]}>{t("more.title")}</Text>

        <FeaturesSection />
        <AppearanceSection />
        <ColorSection />
        <LanguageSection />
        <CookiesSection />
        <WebUntisSection />
        <FeedbackSection />
        <AboutSection />
      </ScrollView>
    </SafeAreaView>
  );
}

const s = StyleSheet.create({
  safe: { flex: 1 },
  content: { paddingBottom: 40, paddingTop: Spacing.sm },
  pageTitle: {
    fontSize: FontSize.xxl,
    fontWeight: FontWeight.bold,
    marginHorizontal: Spacing.base,
    marginBottom: Spacing.xs,
    marginTop: Spacing.md,
  },
});
