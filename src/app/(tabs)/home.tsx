import {
  BusWidget,
  MensaWidget,
  NewsWidget,
  QuickLinksSection,
  UntisWidget,
} from "@/components/widgets";
import { FontSize, FontWeight, Radius, Spacing } from "@/constants/design";
import { DEFAULT_QUICK_LINKS } from "@/constants/quick-links";
import { useAppTheme } from "@/contexts/theme-context";
import { type WidgetId, useWidgets } from "@/contexts/widgets-context";
import { appDateLocale } from "@/utils/untis-helpers";
import { Ionicons } from "@expo/vector-icons";
import React, { useCallback, useRef, useState } from "react";
import { useTranslation } from "react-i18next";
import {
  Platform,
  Pressable,
  RefreshControl,
  ScrollView,
  StyleSheet,
  Switch,
  Text,
  View,
} from "react-native";

function greeting(t: (k: string) => string): string {
  const hour = new Date().getHours();
  if (hour < 12) {
    return t("home.greeting.morning");
  }
  if (hour < 18) {
    return t("home.greeting.afternoon");
  }
  return t("home.greeting.evening");
}

function dateString(language: string): string {
  return new Date().toLocaleDateString(appDateLocale(language), {
    weekday: "long",
    day: "numeric",
    month: "long",
  });
}

function WidgetForId({ id, editMode }: { id: WidgetId; editMode: boolean }) {
  if (id === "mensa") {
    return <MensaWidget editMode={editMode} />;
  }
  if (id === "bus") {
    return <BusWidget editMode={editMode} />;
  }
  if (id === "news") {
    return <NewsWidget editMode={editMode} />;
  }
  if (id === "untis") {
    return <UntisWidget editMode={editMode} />;
  }
  return <QuickLinksSection editMode={editMode} />;
}

function widgetLabel(id: WidgetId, t: (k: string) => string): string {
  const map: Record<WidgetId, string> = {
    untis: t("tabs.webuntis"),
    mensa: t("tabs.mensa"),
    bus: t("tabs.bus"),
    news: t("tabs.news"),
    quicklinks: t("widgets.quicklinks.title"),
  };
  return map[id];
}

export default function HomeScreen() {
  const { colors, colorScheme } = useAppTheme();
  const { t, i18n } = useTranslation();
  const { items, setVisible, reorder, setQuickLinkVisible, quickLinkConfig } =
    useWidgets();
  const [editMode, setEditMode] = useState(false);
  const [refreshing, setRefreshing] = useState(false);
  const refreshKey = useRef(0);

  const s = styles(colors, colorScheme);

  const onRefresh = useCallback(async () => {
    setRefreshing(true);
    refreshKey.current += 1;
    await new Promise((r) => setTimeout(r, 800));
    setRefreshing(false);
  }, []);

  const visibleItems = items.filter((i) => i.visible);
  const hiddenItems = items.filter((i) => !i.visible);

  const moveItem = useCallback(
    (index: number, direction: "up" | "down") => {
      const arr = [...visibleItems];
      const swapIndex = direction === "up" ? index - 1 : index + 1;
      if (swapIndex < 0 || swapIndex >= arr.length) {
        return;
      }
      const a = arr[index];
      const b = arr[swapIndex];
      if (a !== undefined && b !== undefined) {
        arr[index] = b;
        arr[swapIndex] = a;
      }
      const newItems = [
        ...arr.map((item, i) => ({ ...item, order: i })),
        ...hiddenItems.map((h, i) => ({ ...h, order: arr.length + i })),
      ];
      reorder(newItems);
    },
    [visibleItems, hiddenItems, reorder],
  );

  return (
    <View style={s.safe}>
      {/* Header */}
      <View style={s.header}>
        <View>
          <Text style={s.greeting}>{greeting(t)}</Text>
          <Text style={s.date}>{dateString(i18n.language)}</Text>
        </View>
        <Pressable
          onPress={() => setEditMode((e) => !e)}
          style={[s.editBtn, editMode && { backgroundColor: colors.primary }]}
          hitSlop={8}
        >
          <Ionicons
            name={editMode ? "checkmark" : "pencil"}
            size={18}
            color={editMode ? "#fff" : colors.text}
          />
        </Pressable>
      </View>

      {editMode ? (
        <ScrollView
          style={s.scroll}
          contentContainerStyle={s.scrollContent}
          showsVerticalScrollIndicator={false}
        >
          <Text style={s.editSectionLabel}>{t("home.edit.visible")}</Text>
          {visibleItems.map((item, index) => (
            <View
              key={item.id}
              style={[
                s.editRow,
                { backgroundColor: colors.surface, borderColor: colors.border },
              ]}
            >
              <View style={s.orderArrows}>
                <Pressable
                  onPress={() => moveItem(index, "up")}
                  disabled={index === 0}
                  hitSlop={6}
                  style={s.arrowBtn}
                >
                  <Ionicons
                    name="chevron-up"
                    size={18}
                    color={index === 0 ? colors.border : colors.textSecondary}
                  />
                </Pressable>
                <Pressable
                  onPress={() => moveItem(index, "down")}
                  disabled={index === visibleItems.length - 1}
                  hitSlop={6}
                  style={s.arrowBtn}
                >
                  <Ionicons
                    name="chevron-down"
                    size={18}
                    color={
                      index === visibleItems.length - 1
                        ? colors.border
                        : colors.textSecondary
                    }
                  />
                </Pressable>
              </View>
              <Text style={s.editRowLabel}>{widgetLabel(item.id, t)}</Text>
              <Switch
                value={item.visible}
                onValueChange={(v) => setVisible(item.id, v)}
                trackColor={{ false: colors.border, true: colors.primary }}
                thumbColor={Platform.OS === "android" ? "#fff" : undefined}
              />
            </View>
          ))}

          {hiddenItems.length > 0 && (
            <>
              <Text style={[s.editSectionLabel, { marginTop: Spacing.base }]}>
                {t("home.edit.hidden")}
              </Text>
              {hiddenItems.map((item) => (
                <View
                  key={item.id}
                  style={[
                    s.editRow,
                    {
                      backgroundColor: colors.surface,
                      borderColor: colors.border,
                    },
                  ]}
                >
                  <Text
                    style={[s.editRowLabel, { color: colors.textSecondary }]}
                  >
                    {widgetLabel(item.id, t)}
                  </Text>
                  <Pressable
                    onPress={() => setVisible(item.id, true)}
                    style={[s.addBtn, { borderColor: colors.primary }]}
                  >
                    <Ionicons name="add" size={18} color={colors.primary} />
                  </Pressable>
                </View>
              ))}
            </>
          )}

          <Text style={[s.editSectionLabel, { marginTop: Spacing.base }]}>
            {t("home.edit.quicklinks")}
          </Text>
          {DEFAULT_QUICK_LINKS.map((ql) => (
            <View key={ql.id} style={s.toggleRow}>
              <View style={s.toggleLeft}>
                <Ionicons
                  name={ql.icon as never}
                  size={18}
                  color={colors.textSecondary}
                />
                <Text style={s.toggleLabel}>{t(ql.labelKey)}</Text>
              </View>
              <Switch
                value={quickLinkConfig[ql.id] !== false}
                onValueChange={(v) => setQuickLinkVisible(ql.id, v)}
                trackColor={{ false: colors.border, true: colors.primary }}
                thumbColor={Platform.OS === "android" ? "#fff" : undefined}
              />
            </View>
          ))}
        </ScrollView>
      ) : (
        <ScrollView
          style={s.scroll}
          contentContainerStyle={s.scrollContent}
          showsVerticalScrollIndicator={false}
          refreshControl={
            <RefreshControl
              refreshing={refreshing}
              onRefresh={onRefresh}
              tintColor={colors.primary}
            />
          }
        >
          {visibleItems.map((item) => (
            <WidgetForId key={item.id} id={item.id} editMode={false} />
          ))}
        </ScrollView>
      )}
    </View>
  );
}

const styles = (
  colors: ReturnType<typeof useAppTheme>["colors"],
  _scheme: string,
) =>
  StyleSheet.create({
    safe: { flex: 1, backgroundColor: colors.background },
    header: {
      flexDirection: "row",
      alignItems: "flex-start",
      justifyContent: "space-between",
      paddingHorizontal: Spacing.base,
      paddingTop: Spacing.md,
      paddingBottom: Spacing.base,
    },
    greeting: {
      fontSize: FontSize.xxl,
      fontWeight: FontWeight.bold,
      color: colors.text,
      lineHeight: 32,
    },
    date: { fontSize: FontSize.sm, color: colors.textSecondary, marginTop: 2 },
    editBtn: {
      width: 36,
      height: 36,
      borderRadius: Radius.full,
      backgroundColor: colors.surface,
      alignItems: "center",
      justifyContent: "center",
      marginTop: 4,
    },
    scroll: { flex: 1 },
    scrollContent: { paddingBottom: Spacing.xxl, paddingTop: Spacing.sm },
    editSectionLabel: {
      fontSize: FontSize.xs,
      fontWeight: FontWeight.semibold,
      color: colors.textSecondary,
      textTransform: "uppercase",
      letterSpacing: 0.5,
      marginHorizontal: Spacing.base,
      marginBottom: Spacing.sm,
    },
    editRow: {
      flexDirection: "row",
      alignItems: "center",
      borderRadius: Radius.md,
      borderWidth: StyleSheet.hairlineWidth,
      paddingHorizontal: Spacing.base,
      paddingVertical: Spacing.md,
      marginHorizontal: Spacing.base,
      marginBottom: Spacing.sm,
      gap: Spacing.sm,
    },
    editRowLabel: {
      flex: 1,
      fontSize: FontSize.base,
      fontWeight: FontWeight.medium,
      color: colors.text,
    },
    orderArrows: { flexDirection: "column", alignItems: "center", gap: 2 },
    arrowBtn: { padding: 2 },
    addBtn: {
      width: 30,
      height: 30,
      borderRadius: Radius.full,
      borderWidth: 1.5,
      alignItems: "center",
      justifyContent: "center",
    },
    toggleRow: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      paddingHorizontal: Spacing.base,
      paddingVertical: Spacing.sm,
      marginHorizontal: Spacing.base,
      marginBottom: Spacing.xs,
    },
    toggleLeft: { flexDirection: "row", alignItems: "center", gap: Spacing.sm },
    toggleLabel: { fontSize: FontSize.base, color: colors.text },
  });
