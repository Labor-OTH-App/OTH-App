import { WhatsNewModal } from "@/components/whats-new-modal";
import { AppThemeProvider, useAppTheme } from "@/contexts/theme-context";
import { WidgetsProvider } from "@/contexts/widgets-context";
import AsyncStorage from "@react-native-async-storage/async-storage";

import { createAsyncStoragePersister } from "@tanstack/query-async-storage-persister";
import {
  defaultShouldDehydrateQuery,
  QueryClient,
  useQuery,
} from "@tanstack/react-query";
import { PersistQueryClientProvider } from "@tanstack/react-query-persist-client";
import Constants from "expo-constants";
import { Stack } from "expo-router";
import {
  DarkTheme,
  DefaultTheme,
  ThemeProvider,
} from "expo-router/react-navigation";
import { StatusBar } from "expo-status-bar";
import { NavigationBar } from "expo-navigation-bar";
import { useState } from "react";
import { LogBox, Platform, useColorScheme } from "react-native";
import {
  configureReanimatedLogger,
  ReanimatedLogLevel,
} from "react-native-reanimated";
import { registerBackgroundHandlers } from "@/services/notification-service";
import { NotificationPrimerModal } from "@/components/notification-primer-modal";
import { useNotificationPrimer } from "@/hooks/useNotificationPrimer";
import { useNotificationInit } from "@/hooks/useNotificationInit";

import "@/i18n";
import { UntisContextProvider } from "@/contexts/untis-client-context";
import {
  SafeAreaProvider,
  SafeAreaView,
  initialWindowMetrics,
} from "react-native-safe-area-context";
import { polyfillWebCrypto } from "expo-standard-web-crypto";

polyfillWebCrypto();

// Register background handlers early, outside of React lifecycle
registerBackgroundHandlers();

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
    if (SUPPRESSED_WARNINGS.some((w) => msg.includes(w))) {
      return;
    }
    originalWarn(...args);
  };
}

export const unstable_settings = {
  anchor: "(tabs)",
};

export default function RootLayout() {
  const colorScheme = useColorScheme();
  const [showWhatsNew, setShowWhatsNew] = useState(false);
  const [didCheckVersion, setDidCheckVersion] = useState(false);
  const { showPrimer, handleAcceptPrimer, handleDeclinePrimer } =
    useNotificationPrimer();
  useNotificationInit();

  const { data: lastSeenVersion, isSuccess } = useQuery(
    {
      queryKey: ["lastSeenVersion"],
      queryFn: async () => {
        try {
          return (await AsyncStorage.getItem("lastSeenVersion")) || null;
        } catch (e) {
          console.error("Failed to load last seen version", e);
          return null;
        }
      },
    },
    queryClient,
  );

  if (isSuccess && !didCheckVersion) {
    setDidCheckVersion(true);
    const currentVersion = Constants.expoConfig?.version || "1.0.0";
    if (lastSeenVersion && lastSeenVersion !== currentVersion) {
      setShowWhatsNew(true);
    }
  }

  const handleCloseWhatsNew = async () => {
    try {
      const currentVersion = Constants.expoConfig?.version || "1.0.0";
      await AsyncStorage.setItem("lastSeenVersion", currentVersion);
    } catch (e) {
      console.error("Failed to save last seen version", e);
    }
    setShowWhatsNew(false);
  };

  const isDark = colorScheme === "dark";

  return (
    <PersistQueryClientProvider
      client={queryClient}
      persistOptions={{
        persister,
        dehydrateOptions: {
          // Queries with `meta: { persist: false }` stay in memory only.
          shouldDehydrateQuery: (query) =>
            defaultShouldDehydrateQuery(query) && query.meta?.persist !== false,
        },
      }}
    >
      <AppThemeProvider>
        <WidgetsProvider>
          <ThemeProvider value={isDark ? DarkTheme : DefaultTheme}>
            <UntisContextProvider>
              <SafeAreaProvider initialMetrics={initialWindowMetrics}>
                <RootSafeAreaView>
                  <Stack>
                    <Stack.Screen
                      name="(tabs)"
                      options={{ headerShown: false }}
                    />
                  </Stack>
                  <WhatsNewModal
                    visible={showWhatsNew}
                    onClose={handleCloseWhatsNew}
                  />
                  <NotificationPrimerModal
                    visible={showPrimer}
                    onAccept={handleAcceptPrimer}
                    onDecline={handleDeclinePrimer}
                  />
                </RootSafeAreaView>
              </SafeAreaProvider>
            </UntisContextProvider>
          </ThemeProvider>
        </WidgetsProvider>
      </AppThemeProvider>
    </PersistQueryClientProvider>
  );
}

function RootSafeAreaView({ children }: { children: React.ReactNode }) {
  const { colors, colorScheme } = useAppTheme();

  const styleInverted = colorScheme === "dark" ? "light" : "dark";

  return (
    <>
      <StatusBar style={styleInverted} />
      <SafeAreaView
        style={{ flex: 1, backgroundColor: colors.background }}
        edges={["top"]}
      >
        {children}
      </SafeAreaView>
      {Platform.OS === "android" && <NavigationBar style={styleInverted} />}
    </>
  );
}
