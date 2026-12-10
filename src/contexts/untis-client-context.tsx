import { WebUntisClient } from "@/services/webuntis-client";
import { deleteLegacyCredentials } from "@/utils/untis-storage";
import { createContext, use, useEffect, useMemo, type ReactNode } from "react";

type UntisContextType = {
  client: WebUntisClient;
};

const UntisContext = createContext<UntisContextType | null>(null);

export function UntisContextProvider({ children }: { children: ReactNode }) {
  const client = useMemo(() => new WebUntisClient(), []);

  useEffect(() => {
    void deleteLegacyCredentials();
  }, []);

  return (
    <UntisContext.Provider value={{ client }}>{children}</UntisContext.Provider>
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
