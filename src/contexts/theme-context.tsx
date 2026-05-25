import AsyncStorage from "@react-native-async-storage/async-storage";
import React, { createContext, useContext, useEffect, useState } from "react";
import { useColorScheme } from "react-native";

const THEME_STORAGE_KEY = "app_primary_color";
const COLOR_SCHEME_STORAGE_KEY = "app_color_scheme";

export type ColorSchemePreference = "light" | "dark" | "system";

// Available primary colors for user selection
export const PRIMARY_COLORS = [
  { name: "Blue", value: "#007AFF" },
  { name: "Green", value: "#34C759" },
  { name: "Orange", value: "#FF9500" },
  { name: "Purple", value: "#AF52DE" },
  { name: "Red", value: "#FF3B30" },
  { name: "Teal", value: "#5AC8FA" },
  { name: "Pink", value: "#FF2D55" },
  { name: "Indigo", value: "#5856D6" },
] as const;

export type PrimaryColorValue = (typeof PRIMARY_COLORS)[number]["value"];

export type ThemeColors = {
  primary: string;
  background: string;
  surface: string;
  text: string;
  textSecondary: string;
  border: string;
  headerBackground: string;
  cardBackground: string;
  error: string;
};

type ThemeContextType = {
  primaryColor: string;
  setPrimaryColor: (color: string) => void;
  colorScheme: "light" | "dark";
  colorSchemePreference: ColorSchemePreference;
  setColorSchemePreference: (preference: ColorSchemePreference) => void;
  colors: ThemeColors;
};

const ThemeContext = createContext<ThemeContextType | undefined>(undefined);

export function AppThemeProvider({ children }: { children: React.ReactNode }) {
  const systemColorScheme = useColorScheme();
  const [colorSchemePreference, setColorSchemePreferenceState] =
    useState<ColorSchemePreference>("system");
  const [primaryColor, setPrimaryColorState] = useState<string>("#007AFF");

  // Determine effective color scheme based on preference
  const colorScheme: "light" | "dark" =
    colorSchemePreference === "system"
      ? (systemColorScheme ?? "light")
      : colorSchemePreference;

  useEffect(() => {
    const loadSettings = async () => {
      try {
        const [savedColor, savedScheme] = await Promise.all([
          AsyncStorage.getItem(THEME_STORAGE_KEY),
          AsyncStorage.getItem(COLOR_SCHEME_STORAGE_KEY),
        ]);
        if (savedColor) {
          setPrimaryColorState(savedColor);
        }
        if (savedScheme && ["light", "dark", "system"].includes(savedScheme)) {
          setColorSchemePreferenceState(savedScheme as ColorSchemePreference);
        }
      } catch (e) {
        console.error("Failed to load theme settings:", e);
      }
    };
    void loadSettings();
  }, []);

  const setPrimaryColor = async (color: string) => {
    try {
      await AsyncStorage.setItem(THEME_STORAGE_KEY, color);
      setPrimaryColorState(color);
    } catch (e) {
      console.error("Failed to save primary color:", e);
    }
  };

  const setColorSchemePreference = async (
    preference: ColorSchemePreference,
  ) => {
    try {
      await AsyncStorage.setItem(COLOR_SCHEME_STORAGE_KEY, preference);
      setColorSchemePreferenceState(preference);
    } catch (e) {
      console.error("Failed to save color scheme:", e);
    }
  };

  const colors: ThemeColors =
    colorScheme === "dark"
      ? {
          primary: primaryColor,
          background: "#151718",
          surface: "#1E2022",
          text: "#ECEDEE",
          textSecondary: "#9BA1A6",
          border: "#2C2F30",
          headerBackground: "#1E2022",
          cardBackground: "#252829",
          error: "#FF453A",
        }
      : {
          primary: primaryColor,
          background: "#FFFFFF",
          surface: "#F5F5F5",
          text: "#11181C",
          textSecondary: "#687076",
          border: "#E5E5EA",
          headerBackground: "#F5F5F5",
          cardBackground: "#FFFFFF",
          error: "#FF3B30",
        };

  return (
    <ThemeContext.Provider
      value={{
        primaryColor,
        setPrimaryColor,
        colorScheme,
        colorSchemePreference,
        setColorSchemePreference,
        colors,
      }}
    >
      {children}
    </ThemeContext.Provider>
  );
}

export function useAppTheme() {
  const context = useContext(ThemeContext);
  if (context === undefined) {
    throw new Error("useAppTheme must be used within an AppThemeProvider");
  }
  return context;
}
