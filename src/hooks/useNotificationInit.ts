import { useEffect } from "react";
import {
  checkUserPermission,
  getFCMToken,
  getInstallationId,
  listenToNotifications,
} from "@/services/notification-service";

export function useNotificationInit() {
  useEffect(() => {
    const initNotifications = async () => {
      const hasPermission = await checkUserPermission();
      if (hasPermission) {
        const [fcmToken, fid] = await Promise.all([
          getFCMToken(),
          getInstallationId(),
        ]);
        if (__DEV__) {
          console.log("[FCM] Installation ID:", fid);
          console.log("[FCM] Registration Token:", fcmToken);
        }
      }
    };

    void initNotifications();
    const unsubscribe = listenToNotifications();

    return () => {
      unsubscribe();
    };
  }, []);
}
