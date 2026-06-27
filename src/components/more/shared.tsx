import {
  FontSize,
  FontWeight,
  Radius,
  Shadow,
  Spacing,
} from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { Ionicons } from "@expo/vector-icons";
import React from "react";
import { Pressable, StyleSheet, Text, View } from "react-native";

// ─── SectionHeader ───────────────────────────────────────────────────────────

export function SectionHeader({ label }: { label: string }) {
  const { colors } = useAppTheme();
  return (
    <Text style={[sectionHeaderStyle.text, { color: colors.textSecondary }]}>
      {label}
    </Text>
  );
}

const sectionHeaderStyle = StyleSheet.create({
  text: {
    fontSize: FontSize.xs,
    fontWeight: FontWeight.semibold,
    textTransform: "uppercase",
    letterSpacing: 0.5,
    marginHorizontal: Spacing.base,
    marginBottom: Spacing.sm,
    marginTop: Spacing.lg,
  },
});

// ─── SettingsCard ─────────────────────────────────────────────────────────────

export function SettingsCard({ children }: { children: React.ReactNode }) {
  const { colors, colorScheme } = useAppTheme();
  return (
    <View
      style={[
        cardStyle.card,
        {
          backgroundColor: colors.cardBackground,
          borderColor: colors.border,
          borderWidth: colorScheme === "light" ? StyleSheet.hairlineWidth : 0,
        },
        Shadow.card,
      ]}
    >
      {children}
    </View>
  );
}

const cardStyle = StyleSheet.create({
  card: {
    marginHorizontal: Spacing.base,
    borderRadius: Radius.lg,
    overflow: "hidden",
    marginBottom: Spacing.md,
  },
});

// ─── RowItem ──────────────────────────────────────────────────────────────────

export function RowItem({
  icon,
  label,
  onPress,
  value,
  danger,
  children,
  hideDivider,
}: {
  icon?: string;
  label: string;
  onPress?: () => void;
  value?: string;
  danger?: boolean;
  children?: React.ReactNode;
  hideDivider?: boolean;
}) {
  const { colors } = useAppTheme();
  return (
    <Pressable
      onPress={onPress}
      style={({ pressed }) => [
        rowStyle.row,
        { borderBottomColor: colors.border },
        !hideDivider && rowStyle.divider,
        pressed && onPress && { opacity: 0.7 },
      ]}
    >
      {icon && (
        <Ionicons
          name={icon as never}
          size={20}
          color={danger ? colors.error : colors.textSecondary}
          style={rowStyle.icon}
        />
      )}
      <Text
        style={[rowStyle.label, { color: danger ? colors.error : colors.text }]}
      >
        {label}
      </Text>
      <View style={rowStyle.right}>
        {value && (
          <Text style={[rowStyle.value, { color: colors.textSecondary }]}>
            {value}
          </Text>
        )}
        {children}
        {onPress && !children && (
          <Ionicons
            name="chevron-forward"
            size={16}
            color={colors.textTertiary}
          />
        )}
      </View>
    </Pressable>
  );
}

const rowStyle = StyleSheet.create({
  row: {
    flexDirection: "row",
    alignItems: "center",
    paddingHorizontal: Spacing.base,
    paddingVertical: Spacing.md,
    minHeight: 50,
  },
  divider: {
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  icon: {
    marginRight: Spacing.sm,
    width: 24,
    textAlign: "center",
  },
  label: {
    flex: 1,
    fontSize: FontSize.base,
    fontWeight: FontWeight.regular,
  },
  right: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.xs,
  },
  value: {
    fontSize: FontSize.sm,
  },
});
