import React from "react";
import { View, ActivityIndicator } from "react-native";
import { useQuery } from "@tanstack/react-query";
import { applyStoredCookieSelection } from "@/utils/cookies-helper";

type Props = {
  children: React.ReactNode;
  fallback?: React.ReactNode;
};

export default function CookiesReadyGate({ children, fallback }: Props) {
  const { isLoading } = useQuery({
    queryKey: ["cookieSelectionApplied"],
    queryFn: () => applyStoredCookieSelection(),
    meta: { persist: false },
    staleTime: Infinity,
    refetchOnWindowFocus: false,
    retry: false,
    networkMode: "always",
  });

  if (isLoading) {
    return (
      <View style={{ flex: 1, alignItems: "center", justifyContent: "center" }}>
        {fallback ?? <ActivityIndicator size="large" />}
      </View>
    );
  }

  return <>{children}</>;
}
