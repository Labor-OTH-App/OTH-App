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
  surfaceSecondary: string;
  text: string;
  textSecondary: string;
  textTertiary: string;
  border: string;
  borderLight: string;
  headerBackground: string;
  cardBackground: string;
  error: string;
  success: string;
  tabBarBackground: string;
  tabBarBorder: string;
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
      ? systemColorScheme === "dark"
        ? "dark"
        : "light"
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
          background: "#000000",
          surface: "#111111",
          surfaceSecondary: "#1A1A1A",
          text: "#FFFFFF",
          textSecondary: "#8E8E93",
          textTertiary: "#48484A",
          border: "#2C2C2E",
          borderLight: "#1C1C1E",
          headerBackground: "#000000",
          cardBackground: "#111111",
          error: "#FF453A",
          success: "#30D158",
          tabBarBackground: "#000000",
          tabBarBorder: "#2C2C2E",
        }
      : {
          primary: primaryColor,
          background: "#FFFFFF",
          surface: "#F2F2F7",
          surfaceSecondary: "#E5E5EA",
          text: "#000000",
          textSecondary: "#6C6C70",
          textTertiary: "#AEAEB2",
          border: "#E5E5EA",
          borderLight: "#F2F2F7",
          headerBackground: "#FFFFFF",
          cardBackground: "#FFFFFF",
          error: "#FF3B30",
          success: "#34C759",
          tabBarBackground: "#FFFFFF",
          tabBarBorder: "#E5E5EA",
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
