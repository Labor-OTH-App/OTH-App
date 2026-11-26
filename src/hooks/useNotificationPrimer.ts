import { useState, useEffect } from "react";
import AsyncStorage from "@react-native-async-storage/async-storage";
import {
  checkUserPermission,
  requestUserPermission,
  getFCMToken,
  getInstallationId,
  subscribeToTopic,
} from "@/services/notification-service";
import {
  NOTIFICATION_TOPICS,
  STORAGE_KEY_PREFIX,
} from "@/constants/notifications";

const PRIMER_STORAGE_KEY = "has_seen_notification_primer";

export function useNotificationPrimer() {
  const [showPrimer, setShowPrimer] = useState(false);

  useEffect(() => {
    const checkPrimer = async () => {
      try {
        const hasSeen = await AsyncStorage.getItem(PRIMER_STORAGE_KEY);
        const hasPerm = await checkUserPermission();
        if (hasSeen !== "true" && !hasPerm) {
          // Add a slight delay so it doesn't clash with the app load
          setTimeout(() => setShowPrimer(true), 1000);
        }
      } catch (e) {
        console.error("Failed to check primer status", e);
      }
    };
    void checkPrimer();
  }, []);

  const handleAcceptPrimer = async () => {
    await AsyncStorage.setItem(PRIMER_STORAGE_KEY, "true");

    const granted = await requestUserPermission(true);
    // Dismiss primer only after the OS dialog resolves so it serves as a backdrop
    setShowPrimer(false);

    if (granted) {
      // Subscribe to all default topics in parallel
      await Promise.all(
        NOTIFICATION_TOPICS.map(async (topic) => {
          await AsyncStorage.setItem(STORAGE_KEY_PREFIX + topic.id, "true");
          await subscribeToTopic(topic.id);
        }),
      );
      // Also fetch tokens to register immediately
      const [fcmToken, fid] = await Promise.all([
        getFCMToken(),
        getInstallationId(),
      ]);
      if (__DEV__) {
        console.log("[FCM] Primer Accepted - Installation ID:", fid);
        console.log("[FCM] Primer Accepted - Registration Token:", fcmToken);
      }
    }
  };

  const handleDeclinePrimer = async () => {
    setShowPrimer(false);
    await AsyncStorage.setItem(PRIMER_STORAGE_KEY, "true");
  };

  return { showPrimer, handleAcceptPrimer, handleDeclinePrimer };
}
