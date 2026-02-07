import AsyncStorage from '@react-native-async-storage/async-storage';
import React, { createContext, useContext, useEffect, useState } from 'react';
import { useColorScheme } from 'react-native';

const THEME_STORAGE_KEY = 'app_primary_color';

// Available primary colors for user selection
export const PRIMARY_COLORS = [
  { name: 'Blue', value: '#007AFF' },
  { name: 'Green', value: '#34C759' },
  { name: 'Orange', value: '#FF9500' },
  { name: 'Purple', value: '#AF52DE' },
  { name: 'Red', value: '#FF3B30' },
  { name: 'Teal', value: '#5AC8FA' },
  { name: 'Pink', value: '#FF2D55' },
  { name: 'Indigo', value: '#5856D6' },
] as const;

export type PrimaryColorValue = typeof PRIMARY_COLORS[number]['value'];

export interface ThemeColors {
  primary: string;
  background: string;
  surface: string;
  text: string;
  textSecondary: string;
  border: string;
  headerBackground: string;
  cardBackground: string;
  error: string;
}

interface ThemeContextType {
  primaryColor: string;
  setPrimaryColor: (color: string) => void;
  colorScheme: 'light' | 'dark';
  colors: ThemeColors;
}

const ThemeContext = createContext<ThemeContextType | undefined>(undefined);

export function AppThemeProvider({ children }: { children: React.ReactNode }) {
  const systemColorScheme = useColorScheme();
  const colorScheme = systemColorScheme ?? 'light';
  const [primaryColor, setPrimaryColorState] = useState<string>('#007AFF');

  useEffect(() => {
    const loadPrimaryColor = async () => {
      try {
        const savedColor = await AsyncStorage.getItem(THEME_STORAGE_KEY);
        if (savedColor) {
          setPrimaryColorState(savedColor);
        }
      } catch (e) {
        console.error('Failed to load primary color:', e);
      }
    };
    loadPrimaryColor();
  }, []);

  const setPrimaryColor = async (color: string) => {
    try {
      await AsyncStorage.setItem(THEME_STORAGE_KEY, color);
      setPrimaryColorState(color);
    } catch (e) {
      console.error('Failed to save primary color:', e);
    }
  };

  const colors: ThemeColors = colorScheme === 'dark'
    ? {
        primary: primaryColor,
        background: '#151718',
        surface: '#1E2022',
        text: '#ECEDEE',
        textSecondary: '#9BA1A6',
        border: '#2C2F30',
        headerBackground: '#1E2022',
        cardBackground: '#252829',
        error: '#FF453A',
      }
    : {
        primary: primaryColor,
        background: '#FFFFFF',
        surface: '#F5F5F5',
        text: '#11181C',
        textSecondary: '#687076',
        border: '#E5E5EA',
        headerBackground: '#F5F5F5',
        cardBackground: '#FFFFFF',
        error: '#FF3B30',
      };

  return (
    <ThemeContext.Provider value={{ primaryColor, setPrimaryColor, colorScheme, colors }}>
      {children}
    </ThemeContext.Provider>
  );
}

export function useAppTheme() {
  const context = useContext(ThemeContext);
  if (context === undefined) {
    throw new Error('useAppTheme must be used within an AppThemeProvider');
  }
  return context;
}
