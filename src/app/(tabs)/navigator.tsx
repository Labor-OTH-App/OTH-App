import { useAppTheme } from "@/contexts/theme-context";
import React, { useEffect, useRef, useState } from "react";
import { useTranslation } from "react-i18next";
import { Pressable, StyleSheet, Text, View } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { WebView } from "react-native-webview";
import NativeGeoBridge from "@/services/NativeGeoBridge";

export const options = {
  title: "Navigator",
};

export default function NavigatorScreen() {
  const { colors } = useAppTheme();
  const { i18n } = useTranslation();

  const [hasError, setHasError] = useState(false);
  const [webViewKey, setWebViewKey] = useState(0);

  const webRef = useRef(null);
  const geoBridge = useRef(null);

  const uri = `https://urwalking.ur.de/navi/?lang=${i18n.language}`;

  //GPS enable
  useEffect(() => {
    geoBridge.current = new NativeGeoBridge(webRef);

    geoBridge.current.init().then(() => {
      geoBridge.current.sendOnce();
      geoBridge.current.startWatch(5000); //live updates
    });

    return () => {
      geoBridge.current?.stopWatch();
    };
  }, []);

  if (hasError) {
    return (
      <SafeAreaView
        style={[styles.container, { backgroundColor: colors.background }]}
      >
        <View style={styles.errorContainer}>
          <Text style={[styles.errorText, { color: colors.text }]}>
            Failed to load page. Check your connection.
          </Text>

          <Pressable
            style={[styles.retryButton, { backgroundColor: colors.primary }]}
            onPress={() => {
              setHasError(false);
              setWebViewKey((k) => k + 1);
            }}
          >
            <Text style={styles.retryText}>Retry</Text>
          </Pressable>
        </View>
      </SafeAreaView>
    );
  }

  return (
    <SafeAreaView
      style={[styles.container, { backgroundColor: colors.background }]}
    >
      <WebView
        ref={webRef}
        key={webViewKey}
        source={{ uri }}
        startInLoadingState
        javaScriptEnabled
        domStorageEnabled
        onError={() => setHasError(true)}
        onHttpError={() => setHasError(true)}
        onMessage={() => {}}
        injectedJavaScript={`
          const meta = document.createElement('meta');
          meta.setAttribute('name', 'viewport');
          meta.setAttribute('content', 'width=device-width, user-scalable=yes');
          document.getElementsByTagName('head')[0].appendChild(meta);

          true;
        `}
      />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  errorContainer: {
    flex: 1,
    justifyContent: "center",
    alignItems: "center",
    padding: 20,
  },
  errorText: {
    fontSize: 16,
    textAlign: "center",
    marginBottom: 16,
  },
  retryButton: {
    paddingHorizontal: 24,
    paddingVertical: 12,
    borderRadius: 8,
  },
  retryText: {
    color: "#fff",
    fontWeight: "600",
    fontSize: 16,
  },
});