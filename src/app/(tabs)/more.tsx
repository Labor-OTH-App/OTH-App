import { AboutSection } from "@/components/more/about-section";
import { AppearanceSection } from "@/components/more/appearance-section";
import { ColorSection } from "@/components/more/color-section";
import { CookiesSection } from "@/components/more/cookies-section";
import { FeaturesSection } from "@/components/more/features-section";
import { FeedbackSection } from "@/components/more/feedback-section";
import { LanguageSection } from "@/components/more/language-section";
import { NotificationsSection } from "@/components/more/notifications-section";
import { WebUntisSection } from "@/components/more/webuntis-section";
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
        <Text style={[s.pageTitle, { color: colors.text }]}>
          {t("more.title")}
        </Text>

        <FeaturesSection />
        <NotificationsSection />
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
