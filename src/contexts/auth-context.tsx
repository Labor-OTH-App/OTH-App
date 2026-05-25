import AsyncStorage from "@react-native-async-storage/async-storage";
import * as SecureStore from "expo-secure-store";
import React, { createContext, useContext, useState } from "react";

const CREDENTIALS_KEY = "webuntis_credentials";
const COURSE_PREFS_KEY = "webuntis_course_prefs";

type AuthContextType = {
  logoutTrigger: number;
  triggerLogout: () => void;
  deleteAllData: () => Promise<void>;
};

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export function WebUntisAuthProvider({
  children,
}: {
  children: React.ReactNode;
}) {
  const [logoutTrigger, setLogoutTrigger] = useState(0);

  const triggerLogout = () => {
    setLogoutTrigger((prev) => prev + 1);
  };

  const deleteAllData = async () => {
    try {
      await SecureStore.deleteItemAsync(CREDENTIALS_KEY);
      await AsyncStorage.removeItem(COURSE_PREFS_KEY);
      triggerLogout();
    } catch (e) {
      console.error("Failed to delete WebUntis data:", e);
      throw e;
    }
  };

  return (
    <AuthContext.Provider
      value={{ logoutTrigger, triggerLogout, deleteAllData }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useWebUntisAuth() {
  const context = useContext(AuthContext);
  if (context === undefined) {
    throw new Error(
      "useWebUntisAuth must be used within a WebUntisAuthProvider",
    );
  }
  return context;
}

// Helper to check if credentials exist (used by settings)
export async function hasStoredCredentials(): Promise<{
  hasCredentials: boolean;
  username: string | null;
}> {
  try {
    const credentials = await SecureStore.getItemAsync(CREDENTIALS_KEY);

    let username = null;
    if (credentials) {
      const parsed = JSON.parse(credentials);
      username = parsed.username || null;
    }

    return { hasCredentials: !!credentials, username };
  } catch (e) {
    console.error("Failed to check credentials:", e);
    return { hasCredentials: false, username: null };
  }
}
