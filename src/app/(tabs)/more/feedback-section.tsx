import React from "react";
import { useTranslation } from "react-i18next";
import { Linking } from "react-native";
import { RowItem, SectionHeader, SettingsCard } from "./shared";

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
            Linking.openURL(
              "mailto:feedback@oth-regensburg.de?subject=OTH%20App%20Feedback",
            )
          }
          hideDivider={false}
        />
        <RowItem
          icon="bug-outline"
          label={t("more.feedback.report_bug")}
          onPress={() =>
            Linking.openURL(
              "https://github.com/oth-regensburg/oth-app/issues",
            )
          }
          hideDivider
        />
      </SettingsCard>
    </>
  );
}
