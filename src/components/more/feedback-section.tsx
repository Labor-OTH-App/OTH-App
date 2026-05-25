import React from "react";
import { useTranslation } from "react-i18next";
import { Alert, Linking, Platform } from "react-native";
import { RowItem, SectionHeader, SettingsCard } from "./shared";

const STORE_URL = Platform.select({
  ios: "https://apps.apple.com/app/idXXXXXXXXX", // TODO: Add App Store URL
  android: "https://play.google.com/store/apps/details?id=oth.oth_app",
  default: "https://play.google.com/store/apps/details?id=oth.oth_app",
});

const MAIL_URL =
  "mailto:oth-app@oth-regensburg.de?subject=OTH%20App%20Feedback";

async function openMailto(noClientMsg: string) {
  const supported = await Linking.canOpenURL(MAIL_URL);
  if (supported) {
    await Linking.openURL(MAIL_URL);
  } else {
    Alert.alert(noClientMsg);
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
          onPress={() => openMailto(t("more.feedback.no_mail_client"))}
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
