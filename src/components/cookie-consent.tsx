import React, { useState } from "react";
import { View, Text, TouchableOpacity, StyleSheet, ActivityIndicator } from "react-native";
import { useQuery, useQueryClient, useMutation } from "@tanstack/react-query";
import { useTranslation } from "react-i18next";
import { useAppTheme } from "@/contexts/theme-context";
import { CookieSelection, saveCookieSelection, loadCookieSelection, CookieSelectionEntry } from "@/utils/cookies-helper";

export default function CookieConsent() {
  const { isLoading, data } = useQuery({
    queryKey: ["cookieSelection"],
    queryFn: loadCookieSelection,
    staleTime: Infinity,
    refetchOnWindowFocus: false,
    retry: false,
    initialData: new CookieSelection(),
  });

  if (isLoading) return (<View style={{ flex: 1, alignItems: "center", justifyContent: "center" }}>
    <ActivityIndicator size="large" />
  </View>);
  return <CookieConsentSelection initialSelection={data} />;
}

function CookieConsentSelection({ initialSelection }: { initialSelection: CookieSelection }) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();
  const [selection, setSelection] = useState<CookieSelection>(() => new CookieSelection(initialSelection));
  const [accepted, setAccepted] = useState(initialSelection.size > 0);
  const queryClient = useQueryClient();
  const mutation = useMutation({
    mutationFn: async (sel: CookieSelection) => {
      await saveCookieSelection(sel);
      return sel;
    },
    onSuccess: (sel) => {
      queryClient.setQueryData(["cookieSelection"], sel);
      setAccepted(sel.size > 0);
    },
    onError: (err) => console.warn("saveCookieSelection failed:", err),
  });

  const toggleEntry = (entry: CookieSelectionEntry) => {
    setSelection((prev) => {
      const next = new CookieSelection(prev);
      if (next.has(entry)) next.delete(entry);
      else next.add(entry);
      return next;
    });
  };

  const handleToggleAccept = () => {
    if (accepted) {
      const toSave = CookieSelection.fromOptions({
        essential: false,
        analytics: false,
        externalContent: false,
      });
      setSelection(new CookieSelection(toSave));
      setAccepted(false);
      mutation.mutate(toSave);
    } else {
      // user accepts current selection
      const toSave = CookieSelection.fromOptions({
        essential: true,
        analytics: selection.has("analytics"),
        externalContent: selection.has("externalContent"),
      });
      setSelection(new CookieSelection(toSave));
      setAccepted(true);
      mutation.mutate(toSave);
    }
  };

  return <View style={styles.container}>
    <Text style={styles.title}>{t("cookies.title", "Cookie Preferences")}</Text>

    <View style={styles.row}>
      <Text style={styles.label}>{t("cookies.essential", "Essential")}</Text>
      <Text style={styles.small}>✓</Text>
    </View>

    <TouchableOpacity style={styles.row} onPress={() => toggleEntry("analytics")} activeOpacity={0.7}>
      <Text style={styles.label}>{t("cookies.analytics", "Analytics")}</Text>
      <Text style={styles.small}>{selection.has("analytics") ? "✓" : ""}</Text>
    </TouchableOpacity>

    <TouchableOpacity style={styles.row} onPress={() => toggleEntry("externalContent")} activeOpacity={0.7}>
      <Text style={styles.label}>{t("cookies.externalContent", "External Content")}</Text>
      <Text style={styles.small}>{selection.has("externalContent") ? "✓" : ""}</Text>
    </TouchableOpacity>

    <TouchableOpacity
      onPress={() => handleToggleAccept()}
      style={[styles.acceptRow, { borderColor: colors.border, backgroundColor: accepted ? colors.cardBackground : undefined }]}
      activeOpacity={0.7}
    >
      <Text style={[styles.label, styles.acceptLabel]}>
        {accepted ? "☑" : "☐"} {t("cookies.accept", "Accept")}
      </Text>
    </TouchableOpacity>
  </View>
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
    pressed: {
      opacity: 0.7,
    },
  });
