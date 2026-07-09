import { LoginForm } from "@/components/untis";
import { useAppTheme } from "@/contexts/theme-context";
import { useUntisContext } from "@/contexts/untis-client-context";
import { clearCredentials, saveCredentials } from "@/utils/untis-storage";
import { useMutation } from "@tanstack/react-query";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import {
  Alert,
  KeyboardAvoidingView,
  Platform,
  StyleSheet,
  View,
} from "react-native";

export default function UntisLogin() {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [saveCredentialsEnabled, setSaveCredentialsEnabled] = useState(false);
  const { login } = useUntisContext();
  const { t } = useTranslation();
  const { colors } = useAppTheme();
  const styles = createStyles(colors);

  const loginMutation = useMutation<
    void,
    Error,
    { username: string; password: string }
  >({
    mutationFn: async ({ username, password }) => {
      await login(username, password);
    },
    onSuccess: async (_, { username, password }) => {
      if (saveCredentialsEnabled) {
        await saveCredentials(username, password);
      } else {
        await clearCredentials();
      }
    },
    onError: (error) => {
      Alert.alert(
        t("untis.login.login_failed_title"),
        t("untis.login.login_failed_message"),
      );
      console.error("Login failed:", error);
    },
  });

  const handleLogin = () => {
    if (!username.trim() || !password.trim()) {
      Alert.alert(t("errors.fetch_failed"), t("untis.login.enter_credentials"));
      return;
    }
    loginMutation.mutate({ username, password });
  };

  return (
    <View style={styles.container}>
      <KeyboardAvoidingView
        behavior={Platform.OS === "ios" ? "padding" : "height"}
        style={styles.keyboardView}
      >
        <LoginForm
          username={username}
          password={password}
          onUsernameChange={setUsername}
          onPasswordChange={setPassword}
          loading={loginMutation.isPending}
          saveCredentials={saveCredentialsEnabled}
          onSaveCredentialsChange={setSaveCredentialsEnabled}
          onLogin={handleLogin}
        />
      </KeyboardAvoidingView>
    </View>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    keyboardView: {
      flex: 1,
      justifyContent: "center",
    },
  });
