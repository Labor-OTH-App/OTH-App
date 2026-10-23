import {
  WebUntisClient,
  WebUntisNetworkError,
} from "@/services/webuntis-client";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import {
  createContext,
  use,
  useCallback,
  useMemo,
  useState,
  type ReactNode,
} from "react";
import { loadCredentials } from "@/utils/untis-storage";

type UntisContextType = {
  client: WebUntisClient;
  isLoggedIn: boolean;
  login: (username: string, password: string) => Promise<void>;
  logout: () => Promise<void>;
};

const UntisContext = createContext<UntisContextType | null>(null);

export function UntisContextProvider({ children }: { children: ReactNode }) {
  const queryClient = useQueryClient();
  const [isLoggedIn, setIsLoggedIn] = useState(false);
  const [reloginPending, setReloginPending] = useState(false);

  const logout = useCallback(() => {
    void queryClient.resetQueries({ queryKey: ["untis", "autologin"] });
    void queryClient.removeQueries({ queryKey: ["untis", "relogin"] });
    void queryClient.removeQueries({ queryKey: ["courses"] });
    setIsLoggedIn(false);
    return Promise.resolve();
  }, [queryClient]);

  const handleUnauthenticated = useCallback(() => {
    setReloginPending(true);
  }, []);

  const client = useMemo(
    () => new WebUntisClient(handleUnauthenticated),
    [handleUnauthenticated],
  );

  const login = useCallback(
    async (username: string, password: string) => {
      await client.login(username, password);
      setIsLoggedIn(true);
      void queryClient.invalidateQueries({ queryKey: ["courses"] });
    },
    [client, queryClient],
  );

  return (
    <UntisContext.Provider value={{ client, isLoggedIn, login, logout }}>
      <UntisRelogin
        pending={reloginPending}
        login={login}
        logout={logout}
        onSettled={() => setReloginPending(false)}
      >
        {children}
      </UntisRelogin>
    </UntisContext.Provider>
  );
}

function UntisRelogin({
  pending,
  login,
  logout,
  onSettled,
  children,
}: {
  pending: boolean;
  login: (username: string, password: string) => Promise<void>;
  logout: () => Promise<void>;
  onSettled: () => void;
  children: ReactNode;
}) {
  useQuery({
    queryKey: ["untis", "relogin"],
    queryFn: async () => {
      const credentials = await loadCredentials();
      if (!credentials) {
        await logout();
        onSettled();
        return false;
      }

      try {
        await login(credentials.username, credentials.password);
        return true;
      } catch (error) {
        console.error("[WebUntis] Automatic WebUntis re-login failed:", error);
        if (!(error instanceof WebUntisNetworkError)) {
          await logout();
        }
        return false;
      } finally {
        onSettled();
      }
    },
    enabled: pending,
    retry: false,
    staleTime: 0,
    gcTime: 0,
  });

  return children;
}

export function useUntisContext() {
  const context = use(UntisContext);
  if (!context) {
    throw new Error(
      "useUntisContext must be used within an UntisContextProvider",
    );
  }
  return context;
}
