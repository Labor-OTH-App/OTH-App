import { FontSize, FontWeight, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { useNewsData } from "@/services/news-service";
import {
  openUrlWithSystemBrowser,
  shouldAllowWebViewNavigation,
  shouldOpenInSystemBrowser,
} from "@/utils/url-opening";
import { Ionicons } from "@expo/vector-icons";
import React, { useState } from "react";
import { useTranslation } from "react-i18next";
import { Modal, Pressable, StyleSheet, Text, View } from "react-native";
import { WebView } from "react-native-webview";
import { SkeletonBlock } from "./SkeletonRow";
import { WidgetShell } from "./WidgetShell";
import { useSafeAreaInsets } from "react-native-safe-area-context";

type NewsWidgetProps = {
  editMode?: boolean;
  dragHandle?: React.ReactNode;
};

export function NewsWidget({ editMode, dragHandle }: NewsWidgetProps) {
  const { colors } = useAppTheme();
  const { t } = useTranslation();
  const { data, loading } = useNewsData();
  const [openUrl, setOpenUrl] = useState<string | null>(null);
  const [openTitle, setOpenTitle] = useState<string>("");
  const inset = useSafeAreaInsets();

  const isError = !loading && (!data || data.type === "error");

  const s = styles(colors);

  return (
    <>
      <WidgetShell
        title={t("tabs.news")}
        icon={
          <Ionicons
            name="newspaper-outline"
            size={18}
            color={colors.textSecondary}
          />
        }
        targetRoute="/news"
        editMode={editMode}
        dragHandle={dragHandle}
        isQuickLink={isError}
        quickLinkLabel={t("widgets.open_full")}
        disableContentPress={!isError && !loading}
      >
        {loading ? (
          <SkeletonBlock />
        ) : data?.type === "items" ? (
          <>
            {data.items.slice(0, 3).map((item) => (
              <Pressable
                key={item.guid}
                style={({ pressed }) => [s.row, pressed && s.rowPressed]}
                onPress={async () => {
                  if (!editMode) {
                    if (shouldOpenInSystemBrowser(item.link)) {
                      await openUrlWithSystemBrowser(item.link);
                      return;
                    }

                    setOpenTitle(item.title);
                    setOpenUrl(item.link);
                  }
                }}
                disabled={editMode}
              >
                <View style={s.rowContent}>
                  <Text style={s.headline} numberOfLines={2}>
                    {item.title}
                  </Text>
                  {item.description.length > 0 && (
                    <Text style={s.desc} numberOfLines={1}>
                      {item.description}
                    </Text>
                  )}
                </View>
                <Text style={s.date}>{item.pubDateFormatted}</Text>
              </Pressable>
            ))}
          </>
        ) : null}
      </WidgetShell>

      <Modal
        visible={openUrl !== null}
        animationType="slide"
        onRequestClose={() => setOpenUrl(null)}
        transparent
      >
        <View
          style={[
            s.modal,
            {
              backgroundColor: colors.background,
              marginTop: inset.top,
              marginBottom: inset.bottom,
            },
          ]}
        >
          <View style={s.modalHeader}>
            <Text style={s.modalTitle} numberOfLines={1}>
              {openTitle}
            </Text>
            <Pressable onPress={() => setOpenUrl(null)} hitSlop={12}>
              <Ionicons name="close" size={24} color={colors.text} />
            </Pressable>
          </View>
          {openUrl && (
            <WebView
              source={{ uri: openUrl }}
              startInLoadingState
              javaScriptEnabled
              onShouldStartLoadWithRequest={(request) =>
                shouldAllowWebViewNavigation(request.url, openUrl)
              }
              style={{ flex: 1 }}
            />
          )}
        </View>
      </Modal>
    </>
  );
}

const styles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    row: {
      flexDirection: "row",
      alignItems: "flex-start",
      paddingVertical: Spacing.sm,
      borderBottomWidth: StyleSheet.hairlineWidth,
      borderBottomColor: colors.border,
      gap: Spacing.sm,
    },
    rowPressed: {
      opacity: 0.6,
    },
    rowContent: {
      flex: 1,
    },
    headline: {
      fontSize: FontSize.sm,
      fontWeight: FontWeight.semibold,
      color: colors.text,
      lineHeight: 18,
    },
    desc: {
      fontSize: FontSize.xs,
      color: colors.textSecondary,
      marginTop: 2,
    },
    date: {
      fontSize: FontSize.xs,
      color: colors.textTertiary,
      minWidth: 56,
      textAlign: "right",
      marginTop: 2,
    },
    modal: {
      flex: 1,
    },
    modalHeader: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      paddingHorizontal: Spacing.base,
      paddingVertical: Spacing.sm,
      borderBottomWidth: StyleSheet.hairlineWidth,
      borderBottomColor: colors.border,
    },
    modalTitle: {
      flex: 1,
      fontSize: FontSize.base,
      fontWeight: FontWeight.semibold,
      color: colors.text,
      marginRight: Spacing.sm,
    },
  });
