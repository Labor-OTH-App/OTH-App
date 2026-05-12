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

const locations = {
  seyboth: MENSA.SEYBOTH,
  seyboth_evening: MENSA.SEYBOTH_EVENING,
  pruefening: MENSA.PRUEFENING,
} as const;

type LocationKey = keyof typeof locations;

export default function MensaScreen() {
  const { t } = useTranslation();
  const [dropdownOpen, setDropdownOpen] = useState(false);
  const { colors } = useAppTheme();
  const [hasError, setHasError] = useState(false);
  const [webViewKey, setWebViewKey] = useState(0);

  const [location, setLocation] = useState<LocationKey>("seyboth");
  const uri = `${locations[location]}&lang=${i18n.language}`;

  const styles = createStyles(colors);

  const handleSelect = (key: LocationKey) => {
    setLocation(key);
    setHasError(false);
    setDropdownOpen(false);
  };

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.dropdownRow}>
        <Pressable
          onPress={() => {
              setDropdownOpen((o) => !o)
          }}
          style={({ pressed }) => [
            styles.dropdownButton,
            pressed && styles.dropdownItemPressed,
          ]}
          accessibilityRole="combobox"
          accessibilityState={{ expanded: dropdownOpen }}
        >
          <Text style={styles.dropdownLabel}>
            {t(`mensa.locations.${location}`)}
          </Text>
          <Text style={styles.chevron}>▾</Text>
        </Pressable>
      </View>

      {dropdownOpen && (
        <View style={styles.dropdownList}>
          {(Object.keys(locations) as LocationKey[]).map((key) => (
            <Pressable
              key={key}
              onPress={() => handleSelect(key)}
              style={({ pressed }) => [
                styles.dropdownItem,
                key === location && styles.dropdownItemActive,
                pressed && styles.dropdownItemPressed,
              ]}
            >
              <Text
                style={[
                  styles.dropdownItemText,
                  key === location && styles.dropdownItemTextActive,
                ]}
              >
                {t(`mensa.locations.${key}`)}
              </Text>
              {key === location && (
                <Text style={styles.checkmark}>✓</Text>
              )}
            </Pressable>
          ))}
        </View>
      )}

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
    dropdownRow: {
      padding: 8,
      backgroundColor: colors.headerBackground
    },
    dropdownButton: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      paddingVertical: 10,
      paddingHorizontal: 14,
      borderRadius: 8,
      backgroundColor: colors.primary,
    },
    dropdownItemPressed: {
      opacity: 0.9,
    },
    dropdownLabel: {
      color: "#fff",
      fontWeight: "600",
      fontSize: 15,
    },
    chevron: {
      color: "#fff",
      fontSize: 24,
    },
    dropdownList: {
      position: "absolute",
      top: 56,
      left: 8,
      right: 8,
      zIndex: 100,
      backgroundColor: colors.surface,
      borderRadius: 8,
      overflow: "hidden",
      shadowColor: "#000",
      shadowOffset: { width: 0, height: 2 },
      shadowOpacity: 0.12,
      shadowRadius: 4,
      elevation: 10,
    },
    dropdownItem: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      paddingVertical: 12,
      paddingHorizontal: 16,
      borderBottomWidth: StyleSheet.hairlineWidth,
      borderBottomColor: colors.background,
    },
    dropdownItemActive: {
      backgroundColor: colors.primary + "22",
    },
    dropdownItemText: {
      color: colors.text,
      fontWeight: "600",
    },
    dropdownItemTextActive: {
      color: colors.primary,
    },
    checkmark: {
      color: colors.primary,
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
