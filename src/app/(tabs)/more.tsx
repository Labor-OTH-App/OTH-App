import { AboutSection } from "@/components/more/about-section";
import { AppearanceSection } from "@/components/more/appearance-section";
import { ColorSection } from "@/components/more/color-section";
import { CookiesSection } from "@/components/more/cookies-section";
import { FeaturesSection } from "@/components/more/features-section";
import { FeedbackSection } from "@/components/more/feedback-section";
import { LanguageSection } from "@/components/more/language-section";
import { NotificationsSection } from "@/components/more/notifications-section";
import { WebUntisSection } from "@/components/more/webuntis-section";
import { PageTitle } from "@/components/ui/shared";
import { Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { useTranslation } from "react-i18next";
import { ScrollView, StyleSheet, View } from "react-native";

export default function MoreScreen() {
  const { colors } = useAppTheme();
  const { t } = useTranslation();

  return (
    <View style={[s.safe, { backgroundColor: colors.background }]}>
      <ScrollView
        contentContainerStyle={s.content}
        showsVerticalScrollIndicator={false}
      >
        <PageTitle>{t("more.title")}</PageTitle>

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
    </View>
  );
}

const s = StyleSheet.create({
  safe: { flex: 1 },
  content: { paddingBottom: 40, paddingTop: Spacing.sm },
});
