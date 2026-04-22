import React from "react";
import { ActivityIndicator, View } from "react-native";
import { WebView, WebViewProps } from "react-native-webview";
import { applyStoredCookieSelection } from "@/utils/cookies-helper";
import { useQuery } from "@tanstack/react-query";

const CookieAwareWebView = React.forwardRef<WebView, WebViewProps>((props, ref) => {
  const { isLoading } = useQuery({
    queryKey: ["applyStoredCookieSelection"],
    queryFn: applyStoredCookieSelection,
    staleTime: Infinity,
    refetchOnWindowFocus: false,
    retry: false,
  });

  if (isLoading) return <WebViewFallback />;
  return <WebView {...props} ref={ref} />;
});

function WebViewFallback(){
    return (
      <View style={{ flex: 1, alignItems: "center", justifyContent: "center" }}>
        <ActivityIndicator size="large" />
      </View>
    );
}

export default CookieAwareWebView;
