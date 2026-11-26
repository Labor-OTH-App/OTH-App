import {
  PageTitle,
  PrimaryButton,
  RowItem,
  SettingsCard,
  TextField,
} from "@/components/ui/shared";
import { Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { Ionicons } from "@expo/vector-icons";
import React, { useState } from "react";
import { useTranslation } from "react-i18next";
import { Platform, Pressable, StyleSheet, Switch, View } from "react-native";

type LoginFormProps = {
  username: string;
  password: string;
  saveCredentials: boolean;
  loading: boolean;
  onUsernameChange: (value: string) => void;
  onPasswordChange: (value: string) => void;
  onSaveCredentialsChange: (value: boolean) => void;
  onLogin: () => void;
};

export function LoginForm({
  username,
  password,
  saveCredentials,
  loading,
  onUsernameChange,
  onPasswordChange,
  onSaveCredentialsChange,
  onLogin,
}: LoginFormProps) {
  const { colors } = useAppTheme();
  const [showPassword, setShowPassword] = useState(false);
  const { t } = useTranslation();

  return (
    <View style={styles.loginContainer}>
      <PageTitle>{t("untis.login.title")}</PageTitle>
      <SettingsCard>
        <View style={[styles.fields, { borderBottomColor: colors.border }]}>
          <TextField
            placeholder={t("untis.login.username_placeholder")}
            value={username}
            onChangeText={onUsernameChange}
            autoCapitalize="none"
            autoCorrect={false}
          />
          <View>
            <TextField
              style={styles.passwordInput}
              placeholder={t("untis.login.password_placeholder")}
              value={password}
              onChangeText={onPasswordChange}
              secureTextEntry={!showPassword}
              autoCapitalize="none"
              autoCorrect={false}
            />
            <Pressable
              style={styles.toggleButton}
              onPress={() => setShowPassword((s) => !s)}
              accessibilityLabel={
                showPassword
                  ? t("untis.login.hide_password")
                  : t("untis.login.show_password")
              }
            >
              <Ionicons
                name={showPassword ? "eye-off-outline" : "eye-outline"}
                size={20}
                color={colors.textSecondary}
              />
            </Pressable>
          </View>
        </View>
        <RowItem
          label={t("untis.login.save_credentials")}
          hideDivider
          onPress={() => onSaveCredentialsChange(!saveCredentials)}
        >
          <Switch
            pointerEvents="none"
            value={saveCredentials}
            onValueChange={onSaveCredentialsChange}
            trackColor={{ false: colors.border, true: colors.primary }}
            thumbColor={Platform.OS === "android" ? "#fff" : undefined}
          />
        </RowItem>
      </SettingsCard>
      <View style={styles.buttonWrap}>
        <PrimaryButton
          label={t("untis.login.login_button")}
          onPress={onLogin}
          loading={loading}
        />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  loginContainer: {
    flex: 1,
  },
  fields: {
    padding: Spacing.base,
    gap: Spacing.md,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  passwordInput: {
    paddingRight: Spacing.xxl + Spacing.lg,
  },
  toggleButton: {
    position: "absolute",
    right: Spacing.md,
    top: 0,
    bottom: 0,
    justifyContent: "center",
    alignItems: "center",
  },
  buttonWrap: {
    marginHorizontal: Spacing.base,
  },
});
