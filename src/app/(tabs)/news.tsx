import CookiesReadyGate from "@/components/cookies-ready-gate";
import {
  FACULTY_COLORS,
  FACULTY_LABELS,
  FACULTIES as FACULTY_ORDER,
  NEWS_FEEDS,
} from "@/config/faculties";
import { useAppTheme } from "@/contexts/theme-context";
import { useAskForCookieConsent } from "@/utils/news-helper";
import { useMutation } from "@tanstack/react-query";
import { useEffect, useRef, useState } from "react";
import { useTranslation } from "react-i18next";
import type { GestureResponderEvent } from "react-native";
import {
  ActivityIndicator,
  BackHandler,
  ScrollView,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
} from "react-native";
import WebView, { type WebViewNavigation } from "react-native-webview";

export default function NewsScreen() {
  const [selectedFaculty, setSelectedFaculty] = useState<string>("All");
  const askForCookieConsent = useAskForCookieConsent();
  const cookieMutation = useMutation({
    mutationFn: askForCookieConsent,
  });

  const handleSelectFaculty = (faculty: string) => {
    cookieMutation.mutate();
    setSelectedFaculty(faculty);
  };

  const handleBack = () => {
    setSelectedFaculty("All");
  };

  if (selectedFaculty === "All" || cookieMutation.isPending) {
    return <FacultyList onSelect={handleSelectFaculty} />;
  }

  return <FacultyNewsWebView faculty={selectedFaculty} onBack={handleBack} />;
}

function FacultyList({ onSelect }: { onSelect: (faculty: string) => void }) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();

  return (
    <View style={styles.container}>
      <Text style={styles.pageTitle}>{t("news.title")}</Text>
      <ScrollView contentContainerStyle={styles.listContent}>
        {FACULTY_ORDER.map((f) => {
          const label = FACULTY_LABELS[f] || f;
          return (
            <TouchableOpacity
              key={f}
              style={styles.item}
              onPress={() => onSelect(f)}
              activeOpacity={0.7}
            >
              <View
                style={[
                  styles.colorBar,
                  { backgroundColor: FACULTY_COLORS[f] ?? colors.primary },
                ]}
              />

              <View style={styles.itemTextContainer}>
                <Text style={styles.title}>{label}</Text>
              </View>
            </TouchableOpacity>
          );
        })}
      </ScrollView>
    </View>
  );
}

function FacultyNewsWebView({
  faculty,
  onBack,
}: {
  faculty: string;
  onBack: () => void;
}) {
  const { colors } = useAppTheme();
  const { t } = useTranslation();
  const styles = createStyles(colors);
  const url = NEWS_FEEDS[faculty];
  const [loading, setLoading] = useState(false);
  const [canGoBack, setCanGoBack] = useState(false);
  const [hasError, setHasError] = useState(false);
  const [webViewKey, setWebViewKey] = useState(0);
  const webviewRef = useRef<WebView>(null);
  const touchStartX = useRef<number | null>(null);

  // Handle Android hardware back
  useEffect(() => {
    const onHardwareBack = () => {
      if (canGoBack && webviewRef.current) {
        webviewRef.current.goBack();
        return true;
      }
      onBack();
      return true;
    };
    const sub = BackHandler.addEventListener(
      "hardwareBackPress",
      onHardwareBack,
    );
    return () => sub.remove();
  }, [canGoBack, onBack]);

  // Swipe gesture handlers
  const onTouchStart = (e: GestureResponderEvent) => {
    touchStartX.current = e.nativeEvent.pageX;
  };

  const onTouchEnd = (e: GestureResponderEvent) => {
    const endX = e.nativeEvent.pageX;
    const startX = touchStartX.current ?? 0;
    const delta = endX - startX;
    // Right swipe starting from left edge (approx 60px)
    if (startX < 60 && delta > 60) {
      onBack();
    }
    touchStartX.current = null;
  };

  if (!url) {
    return (
      <View style={styles.container}>
        <View style={styles.centerContainer}>
          <Text style={styles.title}>{t("news.no_website")}</Text>
          <TouchableOpacity style={styles.backButton} onPress={onBack}>
            <Text style={styles.backButtonText}>{t("news.back")}</Text>
          </TouchableOpacity>
        </View>
      </View>
    );
  }

  return (
    <View style={styles.container}>
      <View style={styles.flex1}>
        {hasError ? (
          <View style={styles.errorContainer}>
            <Text style={[styles.title, { marginBottom: 8 }]}>
              {t("common.error_loading")}
            </Text>
            <TouchableOpacity
              style={styles.backButton}
              onPress={() => {
                setHasError(false);
                setWebViewKey((k) => k + 1);
              }}
            >
              <Text style={styles.backButtonText}>{t("common.retry")}</Text>
            </TouchableOpacity>
            <TouchableOpacity
              style={[
                styles.backButton,
                { marginTop: 8, backgroundColor: colors.textSecondary },
              ]}
              onPress={onBack}
            >
              <Text style={styles.backButtonText}>{t("news.back")}</Text>
            </TouchableOpacity>
          </View>
        ) : (
          <>
            {loading && (
              <View style={styles.loadingOverlay}>
                <ActivityIndicator size="large" color={colors.primary} />
              </View>
            )}
            {/* CookiesReadyGate loads cookies once and renders its children when ready */}

            {/* Swipe Gesture Area Overlay */}
            <View
              style={styles.gestureArea}
              onStartShouldSetResponder={() => true}
              onResponderGrant={onTouchStart}
              onResponderRelease={onTouchEnd}
            />
            <CookiesReadyGate>
              {/* WebView's React Native 0.88 JSX overload is currently incompatible with its published types. */}
              {/* @ts-expect-error */}
              <WebView
                key={webViewKey}
                ref={webviewRef}
                source={{ uri: url }}
                sharedCookiesEnabled={true}
                onNavigationStateChange={(navState: WebViewNavigation) =>
                  setCanGoBack(navState.canGoBack)
                }
                onLoadStart={() => setLoading(true)}
                onLoadEnd={() => setLoading(false)}
                onError={() => setHasError(true)}
                onHttpError={() => setHasError(true)}
              />
            </CookiesReadyGate>
          </>
        )}
      </View>
    </View>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    pageTitle: {
      fontSize: 32,
      fontWeight: "bold",
      color: colors.text,
      paddingHorizontal: 16,
      paddingTop: 8,
      paddingBottom: 8,
    },
    listContent: {
      padding: 12,
    },
    flex1: {
      flex: 1,
      position: "relative",
    },
    centerContainer: {
      flex: 1,
      alignItems: "center",
      justifyContent: "center",
    },
    errorContainer: {
      flex: 1,
      justifyContent: "center",
      alignItems: "center",
      padding: 20,
    },
    loadingOverlay: {
      ...StyleSheet.absoluteFill,
      alignItems: "center",
      justifyContent: "center",
      backgroundColor: colors.background,
      opacity: 0.9,
      zIndex: 10,
    },
    gestureArea: {
      position: "absolute",
      left: 0,
      top: 0,
      bottom: 0,
      width: 40,
      zIndex: 20,
    },
    item: {
      flexDirection: "row",
      marginBottom: 8,
      borderRadius: 12,
      backgroundColor: colors.cardBackground,
      borderWidth: 1,
      borderColor: colors.border,
      overflow: "hidden",
    },
    title: {
      fontSize: 16,
      fontWeight: "600",
      marginBottom: 0,
      color: colors.text,
    },
    description: {
      fontSize: 14,
      color: colors.textSecondary,
    },
    backButton: {
      marginTop: 12,
      paddingHorizontal: 20,
      paddingVertical: 10,
      borderRadius: 8,
      backgroundColor: colors.primary,
    },
    backButtonText: {
      color: "#fff",
      fontWeight: "600",
    },
    colorBar: {
      width: 8,
      borderRadius: 0,
      marginRight: 6,
      alignSelf: "stretch",
    },

    itemTextContainer: {
      flex: 1,
      justifyContent: "center",
      padding: 16,
    },
  });
