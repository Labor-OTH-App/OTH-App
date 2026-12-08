import de from "@/locales/de.json";
import en from "@/locales/en.json";
import AsyncStorage from "@react-native-async-storage/async-storage";
import * as Localization from "expo-localization";
import { createInstance } from "i18next";
import { initReactI18next } from "react-i18next";

const LANGUAGE_STORAGE_KEY = "user-language";
const SUPPORTED_LANGUAGES = ["de", "en"];

const resources = { en: { translation: en }, de: { translation: de } };

async function getInitialLanguage(): Promise<string> {
  try {
    const saved = await AsyncStorage.getItem(LANGUAGE_STORAGE_KEY);
    if (saved) {
      return saved;
    }
  } catch {
    // Storage unavailable: fall back to the device language.
  }
  try {
    const localeStr =
      Localization.getLocales()[0].languageTag ||
      Intl.DateTimeFormat().resolvedOptions().locale;
    const device = localeStr.split(/[-_]/)[0] ?? "en";
    return SUPPORTED_LANGUAGES.includes(device) ? device : "en";
  } catch {
    return "en";
  }
}

const i18n = createInstance();

void i18n.use(initReactI18next).init({
  resources,
  lng: "en",
  fallbackLng: "en",
  interpolation: { escapeValue: false },
  react: { useSuspense: false },
});

void getInitialLanguage().then((lang) => i18n.changeLanguage(lang));

export function setAppLanguage(lang: string) {
  void i18n.changeLanguage(lang);
  AsyncStorage.setItem(LANGUAGE_STORAGE_KEY, lang).catch(() => {});
}

export default i18n;
