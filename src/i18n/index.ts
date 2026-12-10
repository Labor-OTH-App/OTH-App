import de from "@/locales/de.json";
import en from "@/locales/en.json";
import AsyncStorage from "@react-native-async-storage/async-storage";
import * as Localization from "expo-localization";
import { createInstance } from "i18next";
import { initReactI18next } from "react-i18next";

const LANGUAGE_STORAGE_KEY = "user-language";
const DEFAULT_LANGUAGE = "en";

const resources = { en: { translation: en }, de: { translation: de } };
const SUPPORTED_LANGUAGES = Object.keys(resources);

function getDeviceLocale(): string {
  return (
    Localization.getLocales().at(0)?.languageTag ||
    Intl.DateTimeFormat().resolvedOptions().locale
  );
}

async function getInitialLanguage(): Promise<string> {
  const saved = await AsyncStorage.getItem(LANGUAGE_STORAGE_KEY).catch(
    () => null,
  );
  return saved || getDeviceLocale();
}

const i18n = createInstance();

void i18n.use(initReactI18next).init({
  resources,
  lng: DEFAULT_LANGUAGE,
  fallbackLng: DEFAULT_LANGUAGE,
  supportedLngs: SUPPORTED_LANGUAGES,
  interpolation: { escapeValue: false },
  react: { useSuspense: false },
});

void getInitialLanguage().then(i18n.changeLanguage);

export function setAppLanguage(lang: string) {
  void i18n.changeLanguage(lang);
  AsyncStorage.setItem(LANGUAGE_STORAGE_KEY, lang).catch(() => {});
}

export default i18n;
