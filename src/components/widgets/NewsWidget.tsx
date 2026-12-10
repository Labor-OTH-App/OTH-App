import { FontSize, FontWeight, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { useNewsData } from "@/services/news-service";
import { appDateLocale, formatDateForDisplay } from "@/utils/untis-helpers";
import {
  openUrlWithSystemBrowser,
  shouldOpenInSystemBrowser,
} from "@/utils/url-opening";
import { Ionicons } from "@expo/vector-icons";
import React, { useState } from "react";
import { useTranslation } from "react-i18next";
import { Pressable, StyleSheet, Text, View } from "react-native";
import { SkeletonBlock } from "./SkeletonRow";
import { WidgetShell } from "./WidgetShell";
import { ModalWebView } from "./ModalWebview";

type NewsWidgetProps = {
  editMode?: boolean;
  dragHandle?: React.ReactNode;
};

export function NewsWidget({ editMode, dragHandle }: NewsWidgetProps) {
  const { colors } = useAppTheme();
  const { t, i18n } = useTranslation();
  const { data, loading } = useNewsData();
  const [openUrl, setOpenUrl] = useState<string | null>(null);
  const [openTitle, setOpenTitle] = useState<string>("");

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
                <Text style={s.date}>
                  {item.pubDate
                    ? formatDateForDisplay(
                        new Date(item.pubDate),
                        appDateLocale(i18n.language),
                      )
                    : ""}
                </Text>
              </Pressable>
            ))}
          </>
        ) : null}
      </WidgetShell>
      <ModalWebView
        visible={openUrl !== null}
        uri={openUrl}
        title={openTitle}
        onRequestClose={() => setOpenUrl(null)}
      />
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
  });
