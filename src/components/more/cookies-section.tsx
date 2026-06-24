import CookieConsent from "@/components/cookie-consent";
import React from "react";
import { useTranslation } from "react-i18next";
import { SectionHeader, SettingsCard } from "./shared";

export function CookiesSection() {
  const { t } = useTranslation();

  return (
    <>
      <SectionHeader label={t("cookies.title")} />
      <SettingsCard>
        <CookieConsent />
      </SettingsCard>
    </>
  );
}
