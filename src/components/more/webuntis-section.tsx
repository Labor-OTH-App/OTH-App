import {
  deleteAllUntisData,
  hasStoredCredentials,
} from "@/utils/untis-storage";

import { useUntisContext } from "@/contexts/untis-client-context";
import { useRouter } from "expo-router";
import { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import { Alert } from "react-native";
import { RowItem, SectionHeader, SettingsCard } from "./shared";

export function WebUntisSection() {
  const { logout } = useUntisContext();
  const [hasWebUntisData, setHasWebUntisData] = useState(false);
  const [username, setUsername] = useState<string | null>(null);
  const { t } = useTranslation();
  const router = useRouter();

  useEffect(() => {
    let cancelled = false;
    void hasStoredCredentials().then(({ hasCredentials, username: name }) => {
      if (!cancelled) {
        setHasWebUntisData(hasCredentials);
        setUsername(name);
      }
    });
    return () => {
      cancelled = true;
    };
  }, []);

  const handleDelete = () => {
    Alert.alert(
      t("webuntis.delete_confirm_title"),
      t("webuntis.delete_confirm_message"),
      [
        { text: t("untis.roomSearch.cancel"), style: "cancel" },
        {
          text: t("webuntis.delete_button"),
          style: "destructive",
          onPress: async () => {
            try {
              await Promise.all([deleteAllUntisData(), logout()]);
              setHasWebUntisData(false);
              setUsername(null);
              Alert.alert(
                t("webuntis.delete_success_title"),
                t("webuntis.delete_success_message"),
              );
            } catch {
              Alert.alert(
                t("webuntis.delete_error_title"),
                t("webuntis.delete_error_message"),
              );
            }
          },
        },
      ],
    );
  };

  return (
    <>
      <SectionHeader label={t("webuntis.title")} />
      <SettingsCard>
        {hasWebUntisData ? (
          <>
            <RowItem
              icon="person-outline"
              label={t("webuntis.saved", { username: username ?? "" })}
              value={username ?? ""}
              hideDivider={false}
            />
            <RowItem
              icon="trash-outline"
              label={t("webuntis.delete_button")}
              onPress={handleDelete}
              danger
              hideDivider
            />
          </>
        ) : (
          <RowItem
            icon="log-in-outline"
            label={t("webuntis.no_data")}
            onPress={() => router.push("/untis")}
            hideDivider
          />
        )}
      </SettingsCard>
    </>
  );
}
