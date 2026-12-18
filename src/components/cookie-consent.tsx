import { useAppTheme } from "@/contexts/theme-context";
import type {
  CookieSelection,
  CookieSelectionEntry,
} from "@/utils/cookies-helper";
import {
  DEFAULT_COOKIE_SELECTION,
  saveCookieSelection,
  loadCookieSelection,
} from "@/utils/cookies-helper";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import React, { useState } from "react";
import { useTranslation } from "react-i18next";
import {
  ActivityIndicator,
  StyleSheet,
  Switch,
  Text,
  View,
} from "react-native";

export default function CookieConsent() {
  const { isLoading, data } = useQuery({
    queryKey: ["cookieSelection"],
    queryFn: loadCookieSelection,
    staleTime: Infinity,
    refetchOnWindowFocus: false,
    retry: false,
    placeholderData: DEFAULT_COOKIE_SELECTION,
    networkMode: "always",
  });

  if (isLoading || !data) {
    return (
      <View style={{ flex: 1, alignItems: "center", justifyContent: "center" }}>
        <ActivityIndicator size="large" />
      </View>
    );
  }
  return <CookieConsentSelection initialSelection={data} />;
}

function CookieConsentSelection({
  initialSelection,
}: {
  initialSelection: CookieSelection;
}) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();
  const [selection, setSelection] = useState<CookieSelection>(() => ({
    ...initialSelection,
  }));
  const queryClient = useQueryClient();
  const mutation = useMutation({
    mutationFn: async (sel: CookieSelection) => {
      await saveCookieSelection(sel);
      return sel;
    },
    onSuccess: (sel) => {
      queryClient.setQueryData(["cookieSelection"], sel);
    },
    onError: (err) => console.warn("saveCookieSelection failed:", err),
    networkMode: "always",
  });

  const toggleEntry = (entry: CookieSelectionEntry) => {
    setSelection((prev) => {
      let next: Record<CookieSelectionEntry, boolean>;
      if (prev[entry]) {
        // turning off
        next = { ...prev, [entry]: false };
        if (entry === "essential") {
          // if essentials turned off, turn off all others
          next.analytics = false;
          next.externalContent = false;
        }
      } else {
        // turning on
        next = { ...prev, [entry]: true };
        if (entry !== "essential") {
          // turning any non-essential on must enable essential
          next.essential = true;
        }
      }
      mutation.mutate(next);
      return next;
    });
  };

  return (
    <View style={styles.container}>
      <Text style={[styles.small, styles.scope]}>{t("cookies.scope")}</Text>

      <View style={styles.row}>
        <Text style={styles.label}>{t("cookies.essential", "Essential")}</Text>
        <Switch
          trackColor={{ true: colors.primary }}
          value={selection.essential}
          onValueChange={() => toggleEntry("essential")}
        />
      </View>

      <View style={styles.row}>
        <Text style={styles.label}>{t("cookies.analytics", "Analytics")}</Text>
        <Switch
          trackColor={{ true: colors.primary }}
          value={selection.analytics}
          onValueChange={() => toggleEntry("analytics")}
        />
      </View>

      <View style={styles.row}>
        <Text style={styles.label}>
          {t("cookies.externalContent", "External Content")}
        </Text>
        <Switch
          trackColor={{ true: colors.primary }}
          value={selection.externalContent}
          onValueChange={() => toggleEntry("externalContent")}
        />
      </View>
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
    scope: {
      marginBottom: 4,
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
    acceptRow: {
      marginTop: 12,
      paddingVertical: 10,
      paddingHorizontal: 12,
      borderRadius: 8,
      borderWidth: 1,
      alignItems: "center",
    },
    acceptLabel: {
      fontWeight: "600",
    },
    acceptLabelText: {
      fontWeight: "600",
      color: colors.text,
    },
    acceptedLabelText: {
      color: "#fff",
    },
    acceptedButton: {
      backgroundColor: colors.primary,
      borderWidth: 1,
    },
    unacceptedButton: {
      backgroundColor: "transparent",
      borderWidth: 1,
      borderColor: colors.border,
    },
    pressed: {
      opacity: 0.7,
    },
  });
