import { FontSize, FontWeight, Radius, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { useWidgets } from "@/contexts/widgets-context";
import {
  openUrlWithSystemBrowser,
  shouldOpenInSystemBrowser,
} from "@/utils/url-opening";
import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import React, { useState } from "react";
import { useTranslation } from "react-i18next";
import { Pressable, ScrollView, StyleSheet, Text, View } from "react-native";
import { ModalWebView } from "./ModalWebview";

type QuickLinksSectionProps = {
  editMode?: boolean;
  dragHandle?: React.ReactNode;
};

export function QuickLinksSection({
  editMode,
  dragHandle,
}: QuickLinksSectionProps) {
  const { colors, colorScheme } = useAppTheme();
  const { t } = useTranslation();
  const router = useRouter();
  const { visibleQuickLinks } = useWidgets();
  const [openUrl, setOpenUrl] = useState<string | null>(null);
  const [openTitle, setOpenTitle] = useState<string>("");

  const s = styles(colors, colorScheme);

  return (
    <>
      <View style={s.section}>
        {editMode && (
          <View style={s.editHeader}>
            {dragHandle}
            <Text style={s.sectionLabel}>{t("widgets.quicklinks.title")}</Text>
          </View>
        )}
        {!editMode && (
          <Text style={s.sectionLabel}>{t("widgets.quicklinks.title")}</Text>
        )}
        <ScrollView
          horizontal
          showsHorizontalScrollIndicator={false}
          contentContainerStyle={s.pillRow}
        >
          {visibleQuickLinks.map((link) => (
            <Pressable
              key={link.id}
              style={({ pressed }) => [s.pill, pressed && s.pillPressed]}
              onPress={async () => {
                if (editMode) {
                  return;
                }

                if (link.href) {
                  router.push(link.href as never);
                  return;
                }

                if (!link.url) {
                  return;
                }

                if (shouldOpenInSystemBrowser(link.url)) {
                  await openUrlWithSystemBrowser(link.url);
                  return;
                }

                setOpenTitle(t(link.labelKey));
                setOpenUrl(link.url);
              }}
            >
              <Ionicons
                name={link.icon as never}
                size={16}
                color={colors.text}
              />
              <Text style={s.pillText}>{t(link.labelKey)}</Text>
            </Pressable>
          ))}
        </ScrollView>
      </View>

      {/* In-app WebView modal for quick links */}
      <ModalWebView
        visible={openUrl !== null}
        uri={openUrl}
        title={openTitle}
        onRequestClose={() => setOpenUrl(null)}
      />
    </>
  );
}

const styles = (
  colors: ReturnType<typeof useAppTheme>["colors"],
  _scheme: string,
) =>
  StyleSheet.create({
    section: {
      marginHorizontal: Spacing.base,
      marginBottom: Spacing.md,
    },
    sectionLabel: {
      fontSize: FontSize.xs,
      fontWeight: FontWeight.semibold,
      color: colors.textSecondary,
      textTransform: "uppercase",
      letterSpacing: 0.5,
      marginBottom: Spacing.sm,
      marginLeft: 2,
    },
    editHeader: {
      flexDirection: "row",
      alignItems: "center",
      gap: Spacing.sm,
      marginBottom: Spacing.sm,
    },
    pillRow: {
      gap: Spacing.sm,
      paddingBottom: 2,
    },
    pill: {
      flexDirection: "row",
      alignItems: "center",
      gap: Spacing.xs + 2,
      paddingHorizontal: Spacing.md,
      paddingVertical: Spacing.sm,
      borderRadius: Radius.full,
      backgroundColor: colors.surface,
      borderWidth: StyleSheet.hairlineWidth,
      borderColor: colors.border,
    },
    pillPressed: {
      opacity: 0.7,
    },
    pillText: {
      fontSize: FontSize.sm,
      fontWeight: FontWeight.medium,
      color: colors.text,
    },
  });
