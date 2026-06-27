import { WebUntisClient } from "@/services/webuntis-client";
import { useQueryClient } from "@tanstack/react-query";
import {
  createContext,
  use,
  useCallback,
  useMemo,
  useState,
  type ReactNode,
} from "react";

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

  const logout = useCallback(() => {
    void queryClient.resetQueries({ queryKey: ["untis", "autologin"] });
    void queryClient.removeQueries({ queryKey: ["courses"] });
    setIsLoggedIn(false);
    return Promise.resolve();
  }, [queryClient]);

  const client = useMemo(() => new WebUntisClient(logout), [logout]);

  const login = async (username: string, password: string) => {
    try {
      await client.login(username, password);
      setIsLoggedIn(true);
      void queryClient.invalidateQueries({ queryKey: ["courses"] });
    } catch (error) {
      console.error("Auto login failed:", error);
    }
  };

  return (
    <UntisContext.Provider value={{ client, isLoggedIn, login, logout }}>
      {children}
    </UntisContext.Provider>
  );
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
