import { Link } from "expo-router";
import { useTranslation } from "react-i18next";
import { RowItem, SectionHeader, SettingsCard } from "./shared";

export function FeaturesSection() {
  const { t } = useTranslation();

  return (
    <>
      <SectionHeader label={t("more.features.title")} />
      <SettingsCard>
        <Link href="/(tabs)/news" asChild>
          <RowItem icon="newspaper-outline" label={t("news.title")} />
        </Link>
        <Link href="/(tabs)/navigator" asChild>
          <RowItem icon="walk-outline" label={t("quicklinks.navigator")} />
        </Link>
        <Link href="/(tabs)/jobboerse" asChild>
          <RowItem
            icon="briefcase-outline"
            label={t("jobboard.title")}
            hideDivider
          />
        </Link>
      </SettingsCard>
    </>
  );
}
