import {
  deleteAllUntisData,
  hasStoredCredentials,
} from "@/utils/untis-storage";
import type { ColorSchemePreference } from "@/contexts/theme-context";
import { PRIMARY_COLORS, useAppTheme } from "@/contexts/theme-context";
import i18n, { setAppLanguage } from "@/i18n";
import React, { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import {
  Alert,
  Modal,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
} from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { WebView } from "react-native-webview";
import appConfig from "../../app.json";
import CookieConsent from "@/components/cookie-consent";
import { useUntisContext } from "@/contexts/untis-client-context";
import { WhatsNewModal } from "@/components/whats-new-modal";

const APPEARANCE_OPTIONS: { key: string; value: ColorSchemePreference }[] = [
  { key: "appearance.options.system", value: "system" },
  { key: "appearance.options.light", value: "light" },
  { key: "appearance.options.dark", value: "dark" },
];

export default function SettingsScreen() {
  const {
    primaryColor,
    setPrimaryColor,
    colors,
    colorScheme,
    colorSchemePreference,
    setColorSchemePreference,
  } = useAppTheme();
  const { logout } = useUntisContext();
  const [hasWebUntisData, setHasWebUntisData] = useState(false);
  const [username, setUsername] = useState<string | null>(null);
  const [webViewUrl, setWebViewUrl] = useState<string | null>(null);
  const [showWhatsNew, setShowWhatsNew] = useState(false);

  useEffect(() => {
    const checkWebUntisData = async () => {
      const { hasCredentials, username: name } = await hasStoredCredentials();
      setHasWebUntisData(hasCredentials);
      setUsername(name);
    };
    void checkWebUntisData();
  }, []);

  const handleDeleteWebUntisData = () => {
    Alert.alert(
      t("webuntis.delete_confirm_title"),
      t("webuntis.delete_confirm_message"),
      [
        { text: t("untis.roomSearch.cancel"), style: "cancel" },
        {
          text: t("webuntis.delete_button"),
          style: "destructive",
          onPress: async () => {
            try {
              await Promise.all([deleteAllUntisData(), logout()]);
              setHasWebUntisData(false);
              setUsername(null);
              Alert.alert(
                t("webuntis.delete_success_title"),
                t("webuntis.delete_success_message"),
              );
            } catch {
              Alert.alert(
                t("webuntis.delete_error_title"),
                t("webuntis.delete_error_message"),
              );
            }
          },
        },
      ],
    );
  };

  const styles = createStyles(colors, colorScheme);
  const appVersion = appConfig.expo.version;
  const { t } = useTranslation();

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView contentContainerStyle={styles.content}>
        <Text style={styles.pageTitle}>{t("settings.title")}</Text>

        {/* Appearance Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>{t("appearance.title")}</Text>
          <Text style={styles.sectionDescription}>
            {t("appearance.description")}
          </Text>
          <View style={styles.appearanceRow}>
            {APPEARANCE_OPTIONS.map((option) => (
              <Pressable
                key={option.value}
                style={[
                  styles.appearanceOption,
                  colorSchemePreference === option.value && {
                    backgroundColor: colors.primary,
                    borderColor: colors.primary,
                  },
                ]}
                onPress={() => setColorSchemePreference(option.value)}
              >
                <Text
                  style={[
                    styles.appearanceOptionText,
                    colorSchemePreference === option.value &&
                      styles.appearanceOptionTextSelected,
                  ]}
                >
                  {t(option.key)}
                </Text>
              </Pressable>
            ))}
          </View>
        </View>

        {/* Primary Color Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>{t("primaryColor.title")}</Text>
          <Text style={styles.sectionDescription}>
            {t("primaryColor.description")}
          </Text>
          <View style={styles.colorGrid}>
            {PRIMARY_COLORS.map((color) => (
              <Pressable
                key={color.value}
                style={[
                  styles.colorOption,
                  { backgroundColor: color.value },
                  primaryColor === color.value && styles.colorOptionSelected,
                ]}
                onPress={() => setPrimaryColor(color.value)}
              >
                {primaryColor === color.value && (
                  <Text style={styles.checkmark}>✓</Text>
                )}
              </Pressable>
            ))}
          </View>
        </View>

        {/* WebUntis Data Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>{t("webuntis.title")}</Text>
          {hasWebUntisData ? (
            <>
              <Text style={styles.sectionDescription}>
                {t("webuntis.saved", { username: username || "" })}
              </Text>
              <Pressable
                style={[styles.dangerButton, { borderColor: colors.error }]}
                onPress={handleDeleteWebUntisData}
              >
                <Text
                  style={[styles.dangerButtonText, { color: colors.error }]}
                >
                  {t("webuntis.delete_button")}
                </Text>
              </Pressable>
            </>
          ) : (
            <Text style={styles.sectionDescription}>
              {t("webuntis.no_data")}
            </Text>
          )}
        </View>

        {/* Language Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>
            {t("settings.language.title")}
          </Text>
          <Text style={styles.sectionDescription}>
            {t("settings.language.current", { lang: i18n.language })}
          </Text>
          <View style={{ flexDirection: "row", gap: 12 }}>
            <Pressable
              style={[
                styles.appearanceOption,
                i18n.language === "en" && {
                  backgroundColor: colors.primary,
                  borderColor: colors.primary,
                },
              ]}
              onPress={() => setAppLanguage("en")}
            >
              <Text
                style={[
                  styles.appearanceOptionText,
                  i18n.language === "en" && styles.appearanceOptionTextSelected,
                ]}
              >
                {t("settings.language.english")}
              </Text>
            </Pressable>

            <Pressable
              style={[
                styles.appearanceOption,
                i18n.language === "de" && {
                  backgroundColor: colors.primary,
                  borderColor: colors.primary,
                },
              ]}
              onPress={() => setAppLanguage("de")}
            >
              <Text
                style={[
                  styles.appearanceOptionText,
                  i18n.language === "de" && styles.appearanceOptionTextSelected,
                ]}
              >
                {t("settings.language.german")}
              </Text>
            </Pressable>
          </View>
        </View>

        {/* Cookie Preferences Section */}
        <View style={styles.section}>
          <CookieConsent />
        </View>

        {/* About Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>{t("about.title")}</Text>
          <Text style={styles.sectionDescription}>
            {t("about.description")}
          </Text>
          <Text style={styles.versionText}>
            {t("about.version", { version: appVersion })}
          </Text>

          <View style={styles.legalLinksContainer}>
            <Pressable
              style={styles.legalLink}
              onPress={() => setShowWhatsNew(true)}
            >
              <Text style={[styles.legalLinkText, { color: colors.primary }]}>
                {t("whatsNew.title")}
              </Text>
            </Pressable>

            <Pressable
              style={styles.legalLink}
              onPress={() => {
                const url =
                  i18n.language === "en"
                    ? "https://www.oth-regensburg.de/en/imprint"
                    : "https://www.oth-regensburg.de/impressum";
                setWebViewUrl(url);
              }}
            >
              <Text style={[styles.legalLinkText, { color: colors.primary }]}>
                {t("about.imprint")}
              </Text>
            </Pressable>

            <Pressable
              style={styles.legalLink}
              onPress={() => {
                Alert.alert(t("about.privacy"), t("about.privacy_text"), [
                  { text: t("untis.roomSearch.cancel") },
                ]);
              }}
            >
              <Text style={[styles.legalLinkText, { color: colors.primary }]}>
                {t("about.privacy")}
              </Text>
            </Pressable>
          </View>
        </View>
      </ScrollView>

      <Modal
        visible={webViewUrl !== null}
        animationType="slide"
        onRequestClose={() => setWebViewUrl(null)}
      >
        <SafeAreaView style={{ flex: 1, backgroundColor: colors.background }}>
          <View style={styles.modalHeader}>
            <TouchableOpacity
              onPress={() => setWebViewUrl(null)}
              style={styles.closeButton}
            >
              <Text style={[styles.closeButtonText, { color: colors.primary }]}>
                ✕
              </Text>
            </TouchableOpacity>
          </View>
          {webViewUrl && (
            <WebView
              source={{ uri: webViewUrl }}
              startInLoadingState
              javaScriptEnabled
              domStorageEnabled
            />
          )}
        </SafeAreaView>
      </Modal>
      <WhatsNewModal
        visible={showWhatsNew}
        showFullHistory={true}
        onClose={() => setShowWhatsNew(false)}
      />
    </SafeAreaView>
  );
}

const createStyles = (
  colors: ReturnType<typeof useAppTheme>["colors"],
  colorScheme: "light" | "dark",
) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    content: {
      padding: 20,
    },
    pageTitle: {
      fontSize: 32,
      fontWeight: "bold",
      color: colors.text,
      marginBottom: 24,
    },
    section: {
      marginBottom: 32,
      backgroundColor: colors.cardBackground,
      padding: 16,
      borderRadius: 12,
      borderWidth: colorScheme === "light" ? 1 : 0,
      borderColor: colors.border,
    },
    sectionTitle: {
      fontSize: 18,
      fontWeight: "600",
      color: colors.text,
      marginBottom: 8,
    },
    sectionDescription: {
      fontSize: 14,
      color: colors.textSecondary,
      marginBottom: 16,
    },
    colorGrid: {
      flexDirection: "row",
      flexWrap: "wrap",
      gap: 12,
    },
    colorOption: {
      width: 48,
      height: 48,
      borderRadius: 24,
      justifyContent: "center",
      alignItems: "center",
    },
    colorOptionSelected: {
      borderWidth: 3,
      borderColor: colorScheme === "dark" ? "#FFFFFF" : "#000000",
    },
    checkmark: {
      color: "#FFFFFF",
      fontSize: 20,
      fontWeight: "bold",
      textShadowColor: "rgba(0, 0, 0, 0.5)",
      textShadowOffset: { width: 1, height: 1 },
      textShadowRadius: 2,
    },
    appearanceRow: {
      flexDirection: "row",
      gap: 12,
    },
    appearanceOption: {
      flex: 1,
      paddingVertical: 12,
      paddingHorizontal: 16,
      borderRadius: 8,
      borderWidth: 1,
      borderColor: colors.border,
      alignItems: "center",
    },
    appearanceOptionText: {
      fontSize: 14,
      fontWeight: "600",
      color: colors.text,
    },
    appearanceOptionTextSelected: {
      color: "#FFFFFF",
    },
    dangerButton: {
      paddingVertical: 12,
      paddingHorizontal: 16,
      borderRadius: 8,
      borderWidth: 1,
      alignItems: "center",
    },
    dangerButtonText: {
      fontSize: 16,
      fontWeight: "600",
    },
    versionText: {
      fontSize: 14,
      color: colors.textSecondary,
      marginBottom: 16,
    },
    legalLinksContainer: {
      gap: 8,
      marginTop: 8,
    },
    legalLink: {
      paddingVertical: 8,
    },
    legalLinkText: {
      fontSize: 14,
      fontWeight: "500",
      textDecorationLine: "underline",
    },
    modalHeader: {
      flexDirection: "row",
      justifyContent: "flex-end",
      padding: 16,
      borderBottomWidth: 1,
      borderBottomColor: colors.border,
    },
    closeButton: {
      padding: 8,
    },
    closeButtonText: {
      fontSize: 24,
      fontWeight: "bold",
    },
  });
