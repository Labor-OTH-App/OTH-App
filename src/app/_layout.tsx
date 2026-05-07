import { WebUntisAuthProvider } from "@/contexts/auth-context";
import { AppThemeProvider } from "@/contexts/theme-context";
import { WidgetsProvider } from "@/contexts/widgets-context";
import AsyncStorage from "@react-native-async-storage/async-storage";
import { createAsyncStoragePersister } from "@tanstack/query-async-storage-persister";
import { QueryClient } from "@tanstack/react-query";
import { PersistQueryClientProvider } from "@tanstack/react-query-persist-client";
import {
  DarkTheme,
  DefaultTheme,
  ThemeProvider,
} from "@react-navigation/native";
import { Stack } from "expo-router";
import { StatusBar } from "expo-status-bar";
import { LogBox, useColorScheme } from "react-native";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import {
  configureReanimatedLogger,
  ReanimatedLogLevel,
} from "react-native-reanimated";

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      gcTime: 24 * 60 * 60 * 1000, // keep in memory/persist for 24h
      retry: 1,
    },
  },
});

const persister = createAsyncStoragePersister({
  storage: AsyncStorage,
  key: "oth_query_cache",
});

import "@/i18n";

// Suppress Reanimated warnings from @howljs/calendar-kit
configureReanimatedLogger({
  level: ReanimatedLogLevel.warn,
  strict: false,
});

// Warnings emitted by third-party libraries (calendar-kit, navigation) that we cannot fix
const SUPPRESSED_WARNINGS = [
  "It looks like you might be using shared value",
  "[react-native-gesture-handler] None of the callbacks in the gesture are worklets",
];

// Suppress in LogBox (yellow box)
LogBox.ignoreLogs(SUPPRESSED_WARNINGS);

// Also suppress in the Metro terminal console (development only)
if (__DEV__) {
  const originalWarn = console.warn;
  console.warn = (...args: unknown[]) => {
    const msg = typeof args[0] === "string" ? args[0] : "";
    if (SUPPRESSED_WARNINGS.some((w) => msg.includes(w))) return;
    originalWarn(...args);
  };
}

const queryClient = new QueryClient();

export const unstable_settings = {
  anchor: "(tabs)",
};

export default function RootLayout() {
  const colorScheme = useColorScheme();

  return (
    <PersistQueryClientProvider client={queryClient} persistOptions={{ persister }}>
      <AppThemeProvider>
        <WebUntisAuthProvider>
          <WidgetsProvider>
            <ThemeProvider value={colorScheme === "dark" ? DarkTheme : DefaultTheme}>
              <Stack>
                <Stack.Screen name="(tabs)" options={{ headerShown: false }} />
              </Stack>
              <StatusBar style="auto" />
            </ThemeProvider>
          </WidgetsProvider>
        </WebUntisAuthProvider>
      </AppThemeProvider>
    </PersistQueryClientProvider>
  );
}
