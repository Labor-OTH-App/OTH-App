import { getApp } from "@react-native-firebase/app";
import {
  AuthorizationStatus,
  getInitialNotification,
  getMessaging,
  getToken,
  onMessage,
  onNotificationOpenedApp,
  onTokenRefresh as fcmOnTokenRefresh,
  requestPermission,
  setBackgroundMessageHandler,
  subscribeToTopic as fcmSubscribeToTopic,
  unsubscribeFromTopic as fcmUnsubscribeFromTopic,
} from "@react-native-firebase/messaging";
import { getInstallations, getId } from "@react-native-firebase/installations";
import { Platform, PermissionsAndroid, Alert, Linking } from "react-native";

const getMessagingInstance = () => getMessaging(getApp());

/**
 * Requests notification permission from the user on native platforms
 * or Web Notifications API on web browsers.
 */
export async function checkUserPermission() {
  if (Platform.OS === "web") {
    return (
      typeof Notification !== "undefined" &&
      Notification.permission === "granted"
    );
  }

  if (Platform.OS === "android" && Platform.Version >= 33) {
    return await PermissionsAndroid.check(
      PermissionsAndroid.PERMISSIONS.POST_NOTIFICATIONS,
    );
  }

  const authStatus = await getMessagingInstance().hasPermission();
  return (
    authStatus === AuthorizationStatus.AUTHORIZED ||
    authStatus === AuthorizationStatus.PROVISIONAL
  );
}

export async function requestUserPermission(interactive = false) {
  if (Platform.OS === "web") {
    if (typeof Notification === "undefined") {
      return false;
    }
    if (Notification.permission === "granted") {
      return true;
    }
    if (Notification.permission !== "denied") {
      const permission = await Notification.requestPermission();
      return permission === "granted";
    }
    if (interactive) {
      window.alert("Please enable notifications in your browser settings.");
    }
    return false;
  }

  if (Platform.OS === "android" && Platform.Version >= 33) {
    try {
      const hasPermission = await PermissionsAndroid.check(
        PermissionsAndroid.PERMISSIONS.POST_NOTIFICATIONS,
      );
      if (hasPermission) {
        return true;
      }

      const granted = await PermissionsAndroid.request(
        PermissionsAndroid.PERMISSIONS.POST_NOTIFICATIONS,
      );

      if (granted === PermissionsAndroid.RESULTS.GRANTED) {
        return true;
      }

      if (
        interactive &&
        (granted === PermissionsAndroid.RESULTS.DENIED ||
          granted === PermissionsAndroid.RESULTS.NEVER_ASK_AGAIN)
      ) {
        Alert.alert(
          "Notifications Disabled",
          "Please enable notifications in your device settings to receive updates.",
          [
            { text: "Cancel", style: "cancel" },
            {
              text: "Open Settings",
              onPress: () => void Linking.openSettings(),
            },
          ],
        );
      }
      return false;
    } catch (error) {
      console.error("Failed to request POST_NOTIFICATIONS:", error);
      return false;
    }
  }

  try {
    const currentStatus = await getMessagingInstance().hasPermission();
    if (interactive && currentStatus === AuthorizationStatus.DENIED) {
      Alert.alert(
        "Notifications Disabled",
        "Please enable notifications in your device settings to receive updates.",
        [
          { text: "Cancel", style: "cancel" },
          { text: "Open Settings", onPress: () => void Linking.openSettings() },
        ],
      );
      return false;
    }

    const authStatus = await requestPermission(getMessagingInstance());
    const enabled =
      authStatus === AuthorizationStatus.AUTHORIZED ||
      authStatus === AuthorizationStatus.PROVISIONAL;

    if (!enabled && interactive) {
      Alert.alert(
        "Notifications Disabled",
        "Please enable notifications in your device settings to receive updates.",
        [
          { text: "Cancel", style: "cancel" },
          { text: "Open Settings", onPress: () => void Linking.openSettings() },
        ],
      );
    }
    return enabled;
  } catch (error) {
    console.error("Failed to request push permission:", error);
    return false;
  }
}

/**
 * Gets the direct native FCM Token (works for both iOS and Android).
 * This token can be used directly in the Firebase Console or Cloud Functions
 * to trigger notifications without a proxy.
 */
export async function getFCMToken() {
  if (Platform.OS === "web") {
    return null;
  }

  try {
    const token = await getToken(getMessagingInstance());
    return token;
  } catch (error) {
    console.log("Error getting Firebase FCM token:", error);
  }

  return null;
}

/**
 * Compatibility alias for Firebase integration.
 */
export async function getNativeDeviceToken() {
  return getFCMToken();
}

/**
 * Gets the Firebase Installation ID (FID).
 * Needed for sending test notifications via the Firebase Console.
 */
export async function getInstallationId() {
  if (Platform.OS === "web") {
    return null;
  }

  try {
    const fid = await getId(getInstallations(getApp()));
    return fid;
  } catch (error) {
    console.error("Error getting Firebase Installation ID:", error);
    return null;
  }
}

/**
 * Registers message, notification action, and token refresh hooks.
 * @param onTokenRefresh Optional callback to push fresh tokens to databases
 */
export function listenToNotifications(
  onTokenRefresh?: (token: string) => void,
) {
  if (Platform.OS === "web") {
    return () => {};
  }

  // Handle foreground notifications
  const unsubscribeMessage = onMessage(
    getMessagingInstance(),
    async (remoteMessage) => {
      console.log(
        "[FCM] Foreground message received:",
        JSON.stringify(remoteMessage, null, 2),
      );
    },
  );

  // Handle token refreshes
  const unsubscribeTokenRefresh = fcmOnTokenRefresh(
    getMessagingInstance(),
    (token) => {
      console.log("[FCM] Registration Token refreshed:", token);
      if (onTokenRefresh) {
        onTokenRefresh(token);
      }
    },
  );

  // Handle user interaction with notifications from background state
  const unsubscribeNotificationOpened = onNotificationOpenedApp(
    getMessagingInstance(),
    (remoteMessage) => {
      console.log(
        "[FCM] Notification caused app to open from background state:",
        remoteMessage.notification,
      );
    },
  );

  // Check if app was launched from a quit state via a notification
  void getInitialNotification(getMessagingInstance()).then((remoteMessage) => {
    if (remoteMessage) {
      console.log(
        "[FCM] Notification caused app to open from quit state:",
        remoteMessage.notification,
      );
    }
  });

  return () => {
    unsubscribeMessage();
    unsubscribeTokenRefresh();
    unsubscribeNotificationOpened();
  };
}

export async function subscribeToTopic(topic: string) {
  if (Platform.OS === "web") {
    return;
  }
  await fcmSubscribeToTopic(getMessagingInstance(), topic);
}

export async function unsubscribeFromTopic(topic: string) {
  if (Platform.OS === "web") {
    return;
  }
  await fcmUnsubscribeFromTopic(getMessagingInstance(), topic);
}

export function registerBackgroundHandlers() {
  if (Platform.OS !== "web") {
    try {
      setBackgroundMessageHandler(
        getMessagingInstance(),
        async (remoteMessage) => {
          console.log("[FCM] Background message received:", remoteMessage);
        },
      );
    } catch (error) {
      console.warn("Could not register background message handler:", error);
    }
  }
}
