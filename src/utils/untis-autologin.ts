import { useUntisContext } from "@/contexts/untis-client-context";
import { useQuery } from "@tanstack/react-query";
import { loadCredentials } from "./untis-storage";

export function useAutologin() {
  const { isLoggedIn, login } = useUntisContext();

  const { isLoading, isError, error } = useQuery({
    queryKey: ["untis", "autologin"],
    queryFn: async () => {
      const credentials = await loadCredentials();
      if (!credentials) {
        return false;
      }
      await login(credentials.username, credentials.password);
      return true;
    },
    staleTime: 0,
    gcTime: 0,
    retry: false,
    enabled: !isLoggedIn,
  });

  return { isLoggedIn, isLoading: !isLoggedIn && isLoading, isError, error };
}
