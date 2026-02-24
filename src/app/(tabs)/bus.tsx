import { useAppTheme } from "@/contexts/theme-context";
import React from "react";
import { useTranslation } from "react-i18next";
import { StyleSheet } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { WebView } from "react-native-webview";

export const options = {
  title: "Bus",
};

export default function BusScreen() {
  const { colors } = useAppTheme();
  const { i18n } = useTranslation();

  const uri = `https://efa.rvv.de/rvv/departureMonitor?formik=origin%3Dde%253A09362%253A14030&lng=${i18n.language}`;

  return (
    <SafeAreaView
      style={[styles.container, { backgroundColor: colors.background }]}
    >
      <WebView
        source={{ uri }}
        startInLoadingState
        javaScriptEnabled
        domStorageEnabled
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
});
