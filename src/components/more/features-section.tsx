import { useRouter } from "expo-router";
import React from "react";
import { useTranslation } from "react-i18next";
import { RowItem, SectionHeader, SettingsCard } from "./shared";

export function FeaturesSection() {
  const { t } = useTranslation();
  const router = useRouter();

  return (
    <>
      <SectionHeader label={t("more.features.title")} />
      <SettingsCard>
        <RowItem
          icon="newspaper-outline"
          label={t("news.title")}
          onPress={() => router.push("/news")}
        />
        <RowItem
          icon="walk-outline"
          label="Navigator"
          onPress={() => router.push("/navigator")}
          hideDivider
        />
      </SettingsCard>
    </>
  );
}
