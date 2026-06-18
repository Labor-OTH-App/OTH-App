import {
  FontSize,
  FontWeight,
  Radius,
  Shadow,
  Spacing,
} from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { Ionicons } from "@expo/vector-icons";
import { useRouter } from "expo-router";
import React, { useState } from "react";
import { Animated, Pressable, StyleSheet, Text, View } from "react-native";

type WidgetShellProps = {
  title: string;
  icon: React.ReactNode;
  targetRoute: string;
  children: React.ReactNode;
  editMode?: boolean;
  dragHandle?: React.ReactNode;
  isQuickLink?: boolean;
  quickLinkLabel?: string;
  disableContentPress?: boolean;
};

export function WidgetShell({
  title,
  icon,
  targetRoute,
  children,
  editMode = false,
  dragHandle,
  isQuickLink = false,
  quickLinkLabel,
  disableContentPress = false,
}: WidgetShellProps) {
  const { colors, colorScheme } = useAppTheme();
  const router = useRouter();
  const [scale] = useState(() => new Animated.Value(1));

  const handlePressIn = () => {
    if (!editMode) {
      Animated.spring(scale, {
        toValue: 0.98,
        useNativeDriver: true,
        speed: 50,
      }).start();
    }
  };
  const handlePressOut = () => {
    Animated.spring(scale, {
      toValue: 1,
      useNativeDriver: true,
      speed: 20,
    }).start();
  };

  const s = styles(colors, colorScheme);

  return (
    <Animated.View style={[s.card, { transform: [{ scale }] }]}>
      {/* Header row */}
      <Pressable
        onPressIn={handlePressIn}
        onPressOut={handlePressOut}
        onPress={() => !editMode && router.push(targetRoute as never)}
        disabled={editMode}
        style={s.header}
      >
        <View style={s.headerLeft}>
          {editMode && dragHandle}
          <View style={s.iconWrap}>{icon}</View>
          <Text style={s.title}>{title}</Text>
        </View>
        <Ionicons
          name="chevron-forward"
          size={16}
          color={colors.textSecondary}
          style={s.arrowBtn}
        />
      </Pressable>

      {/* Content */}
      {disableContentPress ? (
        <View style={s.body}>{children}</View>
      ) : (
        <Pressable
          onPressIn={handlePressIn}
          onPressOut={handlePressOut}
          onPress={() => !editMode && router.push(targetRoute as never)}
          disabled={editMode}
        >
          {isQuickLink ? (
            <View style={s.quickLinkBody}>
              <Ionicons
                name="open-outline"
                size={22}
                color={colors.textSecondary}
              />
              <Text style={s.quickLinkText}>{quickLinkLabel ?? "Öffnen"}</Text>
            </View>
          ) : (
            <View style={s.body}>{children}</View>
          )}
        </Pressable>
      )}
    </Animated.View>
  );
}

const styles = (
  colors: ReturnType<typeof useAppTheme>["colors"],
  _scheme: string,
) =>
  StyleSheet.create({
    card: {
      backgroundColor: colors.cardBackground,
      borderRadius: Radius.lg,
      marginHorizontal: Spacing.base,
      marginBottom: Spacing.md,
      borderWidth: StyleSheet.hairlineWidth,
      borderColor: colors.border,
      overflow: "hidden",
      ...Shadow.card,
    },
    header: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      paddingHorizontal: Spacing.base,
      paddingVertical: Spacing.sm + 2,
      borderBottomWidth: StyleSheet.hairlineWidth,
      borderBottomColor: colors.border,
    },
    headerLeft: {
      flexDirection: "row",
      alignItems: "center",
      gap: Spacing.sm,
    },
    iconWrap: {
      width: 28,
      height: 28,
      alignItems: "center",
      justifyContent: "center",
    },
    title: {
      fontSize: FontSize.sm,
      fontWeight: FontWeight.semibold,
      color: colors.textSecondary,
      textTransform: "uppercase",
      letterSpacing: 0.5,
    },
    arrowBtn: {
      padding: 4,
    },
    body: {
      paddingHorizontal: Spacing.base,
      paddingVertical: Spacing.sm,
    },
    quickLinkBody: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "center",
      gap: Spacing.sm,
      paddingVertical: Spacing.lg,
    },
    quickLinkText: {
      fontSize: FontSize.base,
      color: colors.textSecondary,
      fontWeight: FontWeight.medium,
    },
  });
