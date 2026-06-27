import { FEEDBACK_EMAIL, STORE_URL } from "@/config/feedback";
import { useTranslation } from "react-i18next";
import { Alert, Linking } from "react-native";
import { RowItem, SectionHeader, SettingsCard } from "./shared";

async function openMailto(title: string, noClientMsg: string, subject: string) {
  const mailUrl = `mailto:${FEEDBACK_EMAIL}?subject=${encodeURIComponent(subject)}`;
  const supported = await Linking.canOpenURL(mailUrl);
  if (supported) {
    await Linking.openURL(mailUrl);
  } else {
    Alert.alert(title, noClientMsg);
  }
}

export function FeedbackSection() {
  const { t } = useTranslation();

  return (
    <>
      <SectionHeader label={t("more.feedback.title")} />
      <SettingsCard>
        <RowItem
          icon="mail-outline"
          label={t("more.feedback.send")}
          onPress={() =>
            openMailto(
              t("more.feedback.title"),
              t("more.feedback.no_mail_client", { email: FEEDBACK_EMAIL }),
              "OTH App Feedback",
            )
          }
          hideDivider={false}
        />
        <RowItem
          icon="star-outline"
          label={t("more.feedback.rate_app")}
          onPress={() => Linking.openURL(STORE_URL)}
          hideDivider
        />
      </SettingsCard>
    </>
  );
}
