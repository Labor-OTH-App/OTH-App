import { MENSA } from "@/config/mensa";
import { useAppTheme } from "@/contexts/theme-context";
import i18n from "@/i18n";
import React, { useState } from "react";
import { useTranslation } from "react-i18next";
import { Image, Pressable, StyleSheet, Text, View } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { WebView } from "react-native-webview";

export const options = {
  title: i18n.t("tabs.mensa"),
  tabBarIcon: ({ color }: { color: string }) => (
    <Image
      source={require("../../assets/icons/nav_menu/mensa.png")}
      style={{ width: 28, height: 28, tintColor: color }}
    />
  ),
};

export default function MensaScreen() {
  const { t } = useTranslation();
  const [location, setLocation] = useState<
    "seyboth" | "seyboth_evening" | "pruefening"
  >("seyboth");
  const { colors } = useAppTheme();
  const [hasError, setHasError] = useState(false);
  const [webViewKey, setWebViewKey] = useState(0);

  const map = {
    seyboth: MENSA.SEYBOTH,
    seyboth_evening: MENSA.SEYBOTH_EVENING,
    pruefening: MENSA.PRUEFENING,
  };

  const uri = `${map[location] || MENSA.SEYBOTH}&lang=${i18n.language}`;

  const styles = createStyles(colors);

  return (
    <SafeAreaView style={styles.container} edges={['top']}>
      <View style={styles.switchRow}>
        <Pressable
          onPress={() => {
            setLocation("seyboth");
            setHasError(false);
          }}
          style={({ pressed }) => [
            styles.switchButton,
            location === "seyboth" && styles.switchButtonActive,
            pressed && styles.switchButtonPressed,
          ]}
        >
          <Text
            style={[
              styles.switchText,
              location === "seyboth" && styles.switchTextActive,
            ]}
          >
            {t("mensa.locations.seyboth")}
          </Text>
        </Pressable>
        <Pressable
          onPress={() => {
            setLocation("seyboth_evening");
            setHasError(false);
          }}
          style={({ pressed }) => [
            styles.switchButton,
            location === "seyboth_evening" && styles.switchButtonActive,
            pressed && styles.switchButtonPressed,
          ]}
        >
          <Text
            style={[
              styles.switchText,
              location === "seyboth_evening" && styles.switchTextActive,
            ]}
          >
            {t("mensa.locations.seyboth_evening")}
          </Text>
        </Pressable>
        <Pressable
          onPress={() => {
            setLocation("pruefening");
            setHasError(false);
          }}
          style={({ pressed }) => [
            styles.switchButton,
            location === "pruefening" && styles.switchButtonActive,
            pressed && styles.switchButtonPressed,
          ]}
        >
          <Text
            style={[
              styles.switchText,
              location === "pruefening" && styles.switchTextActive,
            ]}
          >
            {t("mensa.locations.pruefening")}
          </Text>
        </Pressable>
      </View>

      {hasError ? (
        <View style={styles.errorContainer}>
          <Text style={styles.errorText}>
            Failed to load page. Check your connection.
          </Text>
          <Pressable
            style={styles.retryButton}
            onPress={() => {
              setHasError(false);
              setWebViewKey((k) => k + 1);
            }}
          >
            <Text style={styles.retryText}>Retry</Text>
          </Pressable>
        </View>
      ) : (
        <WebView
          key={webViewKey}
          source={{ uri }}
          startInLoadingState
          javaScriptEnabled
          domStorageEnabled
          onError={() => setHasError(true)}
          onHttpError={() => setHasError(true)}
          injectedJavaScript={`
            var meta = document.querySelector('meta[name="viewport"]');
            if (!meta) {
              meta = document.createElement('meta');
              meta.setAttribute('name', 'viewport');
              document.getElementsByTagName('head')[0].appendChild(meta);
            }
            meta.setAttribute('content', 'width=762, shrink-to-fit=yes, user-scalable=yes');

            var style = document.createElement('style');
            style.innerHTML = \`body { margin: 0 !important; padding: 0 !important; font-size:clamp(16px, 1.3em, 22px); }
              .panel { display: grid !important; grid-template-columns: repeat(3, 1fr); padding: 20px 0 80px 0; }
              .paItCo-width-5, .paItCo-width-6 { width: auto !important; }
              .panel_item { height: auto !important; padding: 20px 0px 20px 0px; border: 1px solid #ccc; }
              td.ph { font-size:clamp(16px, 1.3em, 22px) }
              table.legende td, td.icontext { font-size:clamp(16px, 1.3em, 22px); }\`;
            document.getElementsByTagName('head')[0].appendChild(style);
            true;
          `}
        />
      )}
    </SafeAreaView>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    switchRow: {
      flexDirection: "row",
      padding: 8,
      backgroundColor: colors.headerBackground,
    },
    switchButton: {
      flex: 1,
      paddingVertical: 10,
      marginHorizontal: 6,
      borderRadius: 8,
      backgroundColor: colors.surface,
      alignItems: "center",
      justifyContent: "center",
    },
    switchButtonActive: {
      backgroundColor: colors.primary,
    },
    switchButtonPressed: {
      opacity: 0.9,
    },
    switchText: {
      color: colors.text,
      fontWeight: "600",
    },
    switchTextActive: {
      color: "#fff",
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
      color: colors.text,
    },
    retryButton: {
      paddingHorizontal: 24,
      paddingVertical: 12,
      borderRadius: 8,
      backgroundColor: colors.primary,
    },
    retryText: {
      color: "#fff",
      fontWeight: "600",
      fontSize: 16,
    },
  });
