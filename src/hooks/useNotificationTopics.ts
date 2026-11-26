import { useState, useEffect, useCallback } from "react";
import AsyncStorage from "@react-native-async-storage/async-storage";
import {
  NOTIFICATION_TOPICS,
  STORAGE_KEY_PREFIX,
} from "../constants/notifications";
import {
  subscribeToTopic,
  unsubscribeFromTopic,
  requestUserPermission,
} from "../services/notification-service";

export function useNotificationTopics() {
  const [subscriptions, setSubscriptions] = useState<Record<string, boolean>>(
    {},
  );
  const [loadingStates, setLoadingStates] = useState<Record<string, boolean>>(
    {},
  );

  useEffect(() => {
    const loadSubscriptions = async () => {
      try {
        const newSubs: Record<string, boolean> = {};
        for (const topic of NOTIFICATION_TOPICS) {
          const val = await AsyncStorage.getItem(STORAGE_KEY_PREFIX + topic.id);
          newSubs[topic.id] = val === "true";
        }
        setSubscriptions(newSubs);
      } catch (e) {
        console.error("Failed to load topic subscriptions", e);
      }
    };

    void loadSubscriptions();
  }, []);

  const toggleTopic = useCallback(async (topicId: string, value: boolean) => {
    // If the user wants to subscribe, make sure they have explicitly granted push permissions
    if (value) {
      const hasPermission = await requestUserPermission(true);
      if (!hasPermission) {
        return; // Early return, do not update UI or AsyncStorage
      }
    }

    // Optimistic update
    setSubscriptions((prev) => ({ ...prev, [topicId]: value }));
    setLoadingStates((prev) => ({ ...prev, [topicId]: true }));

    try {
      await AsyncStorage.setItem(STORAGE_KEY_PREFIX + topicId, String(value));

      if (value) {
        await subscribeToTopic(topicId);
        console.log(`[FCM] Subscribed to topic: ${topicId}`);
      } else {
        await unsubscribeFromTopic(topicId);
        console.log(`[FCM] Unsubscribed from topic: ${topicId}`);
      }
    } catch (e) {
      console.error(`Failed to toggle topic ${topicId}`, e);
      // Revert on failure
      setSubscriptions((prev) => ({ ...prev, [topicId]: !value }));
      throw e;
    } finally {
      setLoadingStates((prev) => ({ ...prev, [topicId]: false }));
    }
  }, []);

  return { subscriptions, loadingStates, toggleTopic };
}
