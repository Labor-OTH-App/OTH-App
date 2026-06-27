/* eslint-disable */
import de from "@/locales/de.json";
import en from "@/locales/en.json";
import AsyncStorage from "@react-native-async-storage/async-storage";
import * as Localization from "expo-localization";
import i18n from "i18next";
import { initReactI18next } from "react-i18next";

const LANGUAGE_STORAGE_KEY = "user-language";

const resources = { en: { translation: en }, de: { translation: de } };

async function getInitialLanguage() {
  try {
    const saved = await AsyncStorage.getItem(LANGUAGE_STORAGE_KEY);
    if (saved) {
      return saved;
    }
  } catch {}
  try {
    // expo-localization >= 15 exposes getLocales() instead of .locale/.locales
    let localeStr: string | undefined = undefined;
    const locales = Localization.getLocales();
    if (locales.length > 0) {
      localeStr = locales[0]?.languageTag;
    }
    // Fallback to Intl if expo-localization is unavailable
    if (!localeStr && typeof Intl !== "undefined" && Intl.DateTimeFormat) {
      const resolved = Intl.DateTimeFormat().resolvedOptions();
      localeStr = resolved?.locale;
    }

    const device = (localeStr || "en").toString().split(/[-_]/)[0] ?? "en";
    return ["de", "en"].includes(device) ? device : "en";
  } catch (e) {
    return "en";
  }
}

void i18n.use(initReactI18next).init({
  resources,
  lng: "en",
  fallbackLng: "en",
  compatibilityJSON: "v4",
  interpolation: { escapeValue: false },
  react: { useSuspense: false },
});

getInitialLanguage().then((lang) => i18n.changeLanguage(lang));

export function setAppLanguage(lang: string) {
  i18n.changeLanguage(lang);
  AsyncStorage.setItem(LANGUAGE_STORAGE_KEY, lang).catch(() => {});
}

export default i18n;
