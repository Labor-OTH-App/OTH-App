import { Platform } from "react-native";

export const FEEDBACK_EMAIL = "oth-app@oth-regensburg.de" as const;

export const STORE_URL = Platform.select({
  ios: "https://apps.apple.com/app/oth-app/id1524480890",
  android: "https://play.google.com/store/apps/details?id=oth.oth_app",
  default: "https://play.google.com/store/apps/details?id=oth.oth_app",
});
