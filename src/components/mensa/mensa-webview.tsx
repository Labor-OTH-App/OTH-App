import { useAppTheme } from "@/contexts/theme-context";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { Pressable, StyleSheet, Text, View } from "react-native";
import { WebView, type WebViewProps } from "react-native-webview";

type MensaWebViewProps = Pick<
  WebViewProps,
  "injectedJavaScript" | "injectedJavaScriptBeforeContentLoaded"
> & {
  uri: string;
};

/** WebView with the shared Mensa error / retry handling. */
export function MensaWebView({ uri, ...injected }: MensaWebViewProps) {
  const { t } = useTranslation();
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const [hasError, setHasError] = useState(false);
  const [webViewKey, setWebViewKey] = useState(0);

  if (hasError) {
    return (
      <View style={styles.errorContainer}>
        <Text style={styles.errorText}>{t("mensa.error_loading")}</Text>
        <Pressable
          style={styles.retryButton}
          onPress={() => {
            setHasError(false);
            setWebViewKey((k) => k + 1);
          }}
        >
          <Text style={styles.retryText}>{t("mensa.error_retry")}</Text>
        </Pressable>
      </View>
    );
  }

  return (
    <WebView
      key={webViewKey}
      source={{ uri }}
      startInLoadingState
      javaScriptEnabled
      domStorageEnabled
      onError={() => setHasError(true)}
      onHttpError={() => setHasError(true)}
      {...injected}
    />
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    errorContainer: {
      flex: 1,
      justifyContent: "center",
      alignItems: "center",
      padding: 20,
    },
    errorText: {
      fontSize: 16,
      textAlign: "center",
      marginBottom: 16,
      color: colors.text,
    },
    retryButton: {
      paddingHorizontal: 24,
      paddingVertical: 12,
      borderRadius: 8,
      backgroundColor: colors.primary,
    },
    retryText: {
      color: "#fff",
      fontWeight: "600",
      fontSize: 16,
    },
  });
