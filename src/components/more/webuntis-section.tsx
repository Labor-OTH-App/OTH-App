import {
  COURSE_PREFS_QUERY_KEY,
  deleteCoursePrefs,
  loadCoursePrefs,
} from "@/utils/untis-storage";
import { usePersonalizedList } from "@/utils/untis-courses";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { useTranslation } from "react-i18next";
import { Alert } from "react-native";
import { RowItem, SectionHeader, SettingsCard } from "./shared";

export function WebUntisSection() {
  const { t } = useTranslation();
  const router = useRouter();
  const queryClient = useQueryClient();

  const { data: prefs } = useQuery({
    queryKey: [COURSE_PREFS_QUERY_KEY],
    queryFn: loadCoursePrefs,
    staleTime: Infinity,
    networkMode: "always",
  });
  const { data: personalizedList = [] } = usePersonalizedList();

  const courseName = !prefs
    ? null
    : "pcid" in prefs
      ? (personalizedList.find(({ id }) => id === prefs.pcid)?.name ?? "")
      : prefs.courseName;

  const handleReset = () => {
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
              await deleteCoursePrefs();
              queryClient.setQueryData([COURSE_PREFS_QUERY_KEY], null);
              queryClient.removeQueries({ queryKey: ["courses"] });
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
        {courseName !== null ? (
          <>
            <RowItem
              icon="calendar-outline"
              label={t("webuntis.selected_course")}
              value={courseName}
              hideDivider={false}
            />
            <RowItem
              icon="trash-outline"
              label={t("webuntis.delete_button")}
              onPress={handleReset}
              danger
              hideDivider
            />
          </>
        ) : (
          <RowItem
            icon="calendar-outline"
            label={t("webuntis.no_data")}
            onPress={() => router.push("/untis")}
            hideDivider
          />
        )}
      </SettingsCard>
    </>
  );
}
