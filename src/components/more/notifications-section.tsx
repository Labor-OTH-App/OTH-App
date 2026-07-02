import { useAppTheme } from "@/contexts/theme-context";
import React from "react";
import { useTranslation } from "react-i18next";
import { Switch, View, ActivityIndicator } from "react-native";
import { RowItem, SectionHeader, SettingsCard } from "./shared";
import { NOTIFICATION_TOPICS } from "@/constants/notifications";
import { useNotificationTopics } from "@/hooks/useNotificationTopics";
import { showToastOrAlert } from "@/utils/ui-helpers";

export function NotificationsSection() {
  const { colors } = useAppTheme();
  const { t } = useTranslation();
  const { subscriptions, loadingStates, toggleTopic } = useNotificationTopics();

  const handleToggle = async (topicId: string, value: boolean) => {
    try {
      await toggleTopic(topicId, value);

      if (value) {
        showToastOrAlert(
          t("notifications.subscribed", {
            defaultValue: "Subscribed successfully",
          }),
        );
      } else {
        showToastOrAlert(
          t("notifications.unsubscribed", {
            defaultValue: "Unsubscribed successfully",
          }),
        );
      }
    } catch {
      showToastOrAlert(
        t("notifications.error", {
          defaultValue: "Failed to update subscription",
        }),
      );
    }
  };

  return (
    <View>
      <SectionHeader label={t("notifications.title")} />
      <SettingsCard>
        {NOTIFICATION_TOPICS.map((topic, idx) => (
          <RowItem
            key={topic.id}
            icon={topic.icon as React.ComponentProps<typeof RowItem>["icon"]}
            label={t(`notifications.topics.${topic.id}`)}
            hideDivider={idx === NOTIFICATION_TOPICS.length - 1}
          >
            <View style={{ flexDirection: "row", alignItems: "center" }}>
              {loadingStates[topic.id] && (
                <ActivityIndicator
                  size="small"
                  color={colors.primary}
                  style={{ marginRight: 8 }}
                />
              )}
              <Switch
                value={!!subscriptions[topic.id]}
                onValueChange={(val) => void handleToggle(topic.id, val)}
                trackColor={{ true: colors.primary }}
                disabled={loadingStates[topic.id]}
              />
            </View>
          </RowItem>
        ))}
      </SettingsCard>
    </View>
  );
}
