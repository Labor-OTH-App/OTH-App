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
import {
  ActivityIndicator,
  Pressable,
  StyleSheet,
  Text,
  TextInput,
  View,
} from "react-native";
import type {
  StyleProp,
  TextInputProps,
  TextStyle,
  ViewStyle,
} from "react-native";

// ─── PageTitle ───────────────────────────────────────────────────────────────

export function PageTitle({
  children,
  style,
}: {
  children: React.ReactNode;
  style?: StyleProp<TextStyle>;
}) {
  const { colors } = useAppTheme();
  return (
    <Text style={[pageTitleStyle.text, { color: colors.text }, style]}>
      {children}
    </Text>
  );
}

const pageTitleStyle = StyleSheet.create({
  text: {
    fontSize: FontSize.xxl,
    fontWeight: FontWeight.bold,
    marginHorizontal: Spacing.base,
    marginBottom: Spacing.xs,
    marginTop: Spacing.md,
  },
});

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
  subtitle,
  onPress,
  value,
  danger,
  children,
  hideDivider,
  hideChevron,
}: {
  icon?: string;
  label: string;
  subtitle?: string;
  onPress?: () => void;
  value?: string;
  danger?: boolean;
  children?: React.ReactNode;
  hideDivider?: boolean;
  hideChevron?: boolean;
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
      <View style={rowStyle.labelWrap}>
        <Text
          style={[
            rowStyle.label,
            subtitle ? rowStyle.labelEmphasis : null,
            { color: danger ? colors.error : colors.text },
          ]}
        >
          {label}
        </Text>
        {subtitle ? (
          <Text style={[rowStyle.subtitle, { color: colors.textSecondary }]}>
            {subtitle}
          </Text>
        ) : null}
      </View>
      <View style={rowStyle.right}>
        {value ? (
          <Text
            style={[rowStyle.value, { color: colors.textSecondary }]}
            numberOfLines={1}
          >
            {value}
          </Text>
        ) : null}
        {children}
        {onPress && !children && !hideChevron && (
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
  labelWrap: {
    flex: 1,
  },
  label: {
    fontSize: FontSize.base,
    fontWeight: FontWeight.regular,
  },
  labelEmphasis: {
    fontWeight: FontWeight.semibold,
  },
  subtitle: {
    fontSize: FontSize.sm,
    marginTop: 2,
  },
  right: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.xs,
  },
  value: {
    fontSize: FontSize.sm,
    flexShrink: 1,
  },
});

// ─── TextField ───────────────────────────────────────────────────────────────

export function TextField({
  style,
  placeholderTextColor,
  ...props
}: TextInputProps) {
  const { colors } = useAppTheme();
  return (
    <TextInput
      placeholderTextColor={placeholderTextColor ?? colors.textSecondary}
      style={[
        textFieldStyle.input,
        {
          borderColor: colors.border,
          color: colors.text,
          backgroundColor: colors.surface,
        },
        style,
      ]}
      {...props}
    />
  );
}

const textFieldStyle = StyleSheet.create({
  input: {
    height: 48,
    borderWidth: StyleSheet.hairlineWidth,
    borderRadius: Radius.md,
    paddingHorizontal: Spacing.md,
    fontSize: FontSize.base,
  },
});

// ─── Buttons ─────────────────────────────────────────────────────────────────

type ButtonProps = {
  label: string;
  onPress: () => void;
  disabled?: boolean;
  loading?: boolean;
  style?: StyleProp<ViewStyle>;
};

export function PrimaryButton({
  label,
  onPress,
  disabled,
  loading,
  style,
}: ButtonProps) {
  const { colors } = useAppTheme();
  const inactive = disabled || loading;
  return (
    <Pressable
      onPress={onPress}
      disabled={inactive}
      style={[
        buttonStyle.button,
        { backgroundColor: colors.primary },
        inactive && buttonStyle.disabled,
        style,
      ]}
    >
      {loading ? (
        <ActivityIndicator color="#fff" />
      ) : (
        <Text style={buttonStyle.primaryLabel}>{label}</Text>
      )}
    </Pressable>
  );
}

export function SecondaryButton({
  label,
  onPress,
  disabled,
  loading,
  style,
}: ButtonProps) {
  const { colors } = useAppTheme();
  const inactive = disabled || loading;
  return (
    <Pressable
      onPress={onPress}
      disabled={inactive}
      style={[
        buttonStyle.button,
        {
          backgroundColor: colors.surface,
          borderColor: colors.border,
          borderWidth: StyleSheet.hairlineWidth,
        },
        inactive && buttonStyle.disabled,
        style,
      ]}
    >
      {loading ? (
        <ActivityIndicator color={colors.text} />
      ) : (
        <Text style={[buttonStyle.secondaryLabel, { color: colors.text }]}>
          {label}
        </Text>
      )}
    </Pressable>
  );
}

const buttonStyle = StyleSheet.create({
  button: {
    paddingVertical: Spacing.md,
    paddingHorizontal: Spacing.lg,
    borderRadius: Radius.md,
    alignItems: "center",
    justifyContent: "center",
  },
  disabled: {
    opacity: 0.6,
  },
  primaryLabel: {
    color: "#fff",
    fontSize: FontSize.base,
    fontWeight: FontWeight.semibold,
  },
  secondaryLabel: {
    fontSize: FontSize.base,
    fontWeight: FontWeight.semibold,
  },
});

const ICON_BUTTON_SIZE = 36;

export function IconButton({
  name,
  onPress,
  active,
  accessibilityLabel,
}: {
  name: React.ComponentProps<typeof Ionicons>["name"];
  onPress?: () => void;
  active?: boolean;
  accessibilityLabel?: string;
}) {
  const { colors } = useAppTheme();
  return (
    <Pressable
      onPress={onPress}
      accessibilityLabel={accessibilityLabel}
      hitSlop={8}
      style={[
        iconButtonStyle.button,
        { backgroundColor: active ? colors.primary : colors.surface },
      ]}
    >
      <Ionicons name={name} size={18} color={active ? "#fff" : colors.text} />
    </Pressable>
  );
}

const iconButtonStyle = StyleSheet.create({
  button: {
    width: ICON_BUTTON_SIZE,
    height: ICON_BUTTON_SIZE,
    borderRadius: Radius.full,
    alignItems: "center",
    justifyContent: "center",
  },
});
