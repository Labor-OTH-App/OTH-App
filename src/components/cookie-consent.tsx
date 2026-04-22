import React, { useEffect, useState } from "react";
import { View, Text, Pressable, StyleSheet } from "react-native";
import { useTranslation } from "react-i18next";
import { useAppTheme } from "@/contexts/theme-context";
import { CookieSelection, saveCookieSelection, CookieSelectionEntry } from "@/utils/cookies-helper";

export default function CookieConsent() {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();

  const [analytics, setAnalytics] = useState(false);
  const [externalContent, setExternalContent] = useState(false);

  const toggle = (setter: (v: boolean) => void, v: boolean) => setter(!v);

  const handleSave = async () => {
    const selection = CookieSelection.fromOptions({
      essential: true,
      analytics,
      externalContent,
    });
    await saveCookieSelection(selection);
  };

  return (
    <View style={styles.container}>
      <Text style={styles.title}>{t("cookies.title", "Cookie Preferences")}</Text>

      <View style={styles.row}>
        <Text style={styles.label}>{t("cookies.essential", "Essential")}</Text>
        <Text style={styles.small}>✓</Text>
      </View>

      <Pressable style={styles.row} onPress={() => toggle(setAnalytics, analytics)}>
        <Text style={styles.label}>{t("cookies.analytics", "Analytics")}</Text>
        <Text style={styles.small}>{analytics ? "✓" : ""}</Text>
      </Pressable>

      <Pressable style={styles.row} onPress={() => toggle(setExternalContent, externalContent)}>
        <Text style={styles.label}>{t("cookies.externalContent", "External Content")}</Text>
        <Text style={styles.small}>{externalContent ? "✓" : ""}</Text>
      </Pressable>

      <Pressable style={[styles.saveButton, { backgroundColor: colors.primary }]} onPress={handleSave}>
        <Text style={styles.saveText}>{t("cookies.save", "Save")}</Text>
      </Pressable>
    </View>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      padding: 12,
      borderRadius: 12,
    },
    title: {
      fontSize: 16,
      fontWeight: "600",
      color: colors.text,
      marginBottom: 8,
    },
    row: {
      flexDirection: "row",
      justifyContent: "space-between",
      alignItems: "center",
      paddingVertical: 8,
    },
    label: {
      color: colors.text,
    },
    small: {
      color: colors.textSecondary,
    },
    saveButton: {
      marginTop: 12,
      paddingVertical: 10,
      borderRadius: 8,
      alignItems: "center",
    },
    saveText: {
      color: "#fff",
      fontWeight: "600",
    },
  });
