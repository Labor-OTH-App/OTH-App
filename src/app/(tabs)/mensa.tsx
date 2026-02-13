import { MENSA } from "@/config/mensa";
import { useAppTheme } from "@/contexts/theme-context";
import i18n from "@/i18n";
import React, { useState } from "react";
import { useTranslation } from "react-i18next";
import { Image, Pressable, StyleSheet, Text, View } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { WebView } from "react-native-webview";

export const options = {
  title: i18n.t('tabs.mensa'),
  tabBarIcon: ({ color }: { color: string }) => (
    <Image
      source={require("../../assets/icons/nav_menu/mensa.png")}
      style={{ width: 28, height: 28, tintColor: color }}
    />
  ),
};

export default function MensaScreen() {
  const { t } = useTranslation();
  const [location, setLocation] = useState<"seyboth" | "pruefening">("seyboth");
  const { colors } = useAppTheme();

  const uri = location === "seyboth" ? MENSA.SEYBOTH : MENSA.PRUEFENING;

  const styles = createStyles(colors);

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.switchRow}>
        <Pressable
          onPress={() => setLocation("seyboth")}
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
            {t('mensa.locations.seyboth')}
          </Text>
        </Pressable>
        <Pressable
          onPress={() => setLocation("pruefening")}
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
            {t('mensa.locations.pruefening')}
          </Text>
        </Pressable>
      </View>

      <WebView
        source={{ uri }}
        startInLoadingState
        javaScriptEnabled
        domStorageEnabled
        injectedJavaScript={`
          const meta = document.createElement('meta');
          meta.setAttribute('name', 'viewport');
          let contentWidth = document.body.scrollWidth;
          const tables = document.getElementsByTagName('table');
          if (tables.length > 0) {
             let maxW = 0;
             for(let i=0; i<tables.length; i++) {
                maxW = Math.max(maxW, tables[i].offsetWidth);
             }
             if (maxW > 300) contentWidth = maxW;
          }
          meta.setAttribute('content', 'width=' + contentWidth + ', user-scalable=yes');
          document.getElementsByTagName('head')[0].appendChild(meta);
          true;
        `}
      />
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
  });
