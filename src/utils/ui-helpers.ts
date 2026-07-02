import { Alert, Platform, ToastAndroid } from "react-native";

/**
 * Shows a brief message to the user.
 * Uses a Toast on Android and an Alert on other platforms (e.g. iOS).
 */
export function showToastOrAlert(message: string) {
  if (Platform.OS === "android") {
    ToastAndroid.show(message, ToastAndroid.SHORT);
  } else if (Platform.OS !== "web") {
    Alert.alert(message);
  } else {
    // For web, you might want a different implementation or just console.log
    // console.log(message);
    // Alternatively alert(message) for web if needed
    window.alert?.(message);
  }
}
