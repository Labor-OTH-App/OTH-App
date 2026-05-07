import { hasStoredCredentials, useWebUntisAuth } from "@/contexts/auth-context";
import {
  ColorSchemePreference,
  PRIMARY_COLORS,
  useAppTheme,
} from "@/contexts/theme-context";
import { FontSize, FontWeight, Radius, Shadow, Spacing } from "@/constants/design";
import i18n, { setAppLanguage } from "@/i18n";
import React, { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import {
  Alert,
  Linking,
  Modal,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
} from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { WebView } from "react-native-webview";
import appConfig from "../../app.json";
import { useRouter } from "expo-router";
import { Ionicons } from "@expo/vector-icons";
import CookieConsent from "@/components/cookie-consent";

const APPEARANCE_OPTIONS: { key: string; value: ColorSchemePreference; icon: string }[] = [
  { key: "appearance.options.system", value: "system", icon: "phone-portrait-outline" },
  { key: "appearance.options.light", value: "light", icon: "sunny-outline" },
  { key: "appearance.options.dark", value: "dark", icon: "moon-outline" },
];

const LANGUAGES = [
  { code: "de", label: "Deutsch", flag: "🇩🇪" },
  { code: "en", label: "English", flag: "🇬🇧" },
];

function SectionHeader({ label }: { label: string }) {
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

function SettingsCard({ children }: { children: React.ReactNode }) {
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

function RowItem({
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
        style={[
          rowStyle.label,
          { color: danger ? colors.error : colors.text },
        ]}
      >
        {label}
      </Text>
      <View style={rowStyle.right}>
        {value && <Text style={[rowStyle.value, { color: colors.textSecondary }]}>{value}</Text>}
        {children}
        {onPress && !children && (
          <Ionicons name="chevron-forward" size={16} color={colors.textTertiary} />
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

export default function MoreScreen() {
  const {
    primaryColor,
    setPrimaryColor,
    colors,
    colorScheme,
    colorSchemePreference,
    setColorSchemePreference,
  } = useAppTheme();
  const { deleteAllData } = useWebUntisAuth();
  const [hasWebUntisData, setHasWebUntisData] = useState(false);
  const [username, setUsername] = useState<string | null>(null);
  const [webViewUrl, setWebViewUrl] = useState<string | null>(null);
  const [webViewTitle, setWebViewTitle] = useState<string>("");
  const { t } = useTranslation();
  const router = useRouter();
  const appVersion = appConfig?.expo?.version ?? "1.0.0";

  useEffect(() => {
    checkWebUntisData();
  }, []);

  const checkWebUntisData = async () => {
    const { hasCredentials, username: name } = await hasStoredCredentials();
    setHasWebUntisData(hasCredentials);
    setUsername(name);
  };

  const openLink = (url: string, title: string) => {
    setWebViewTitle(title);
    setWebViewUrl(url);
  };

  const handleDeleteWebUntisData = () => {
    Alert.alert(
      t("webuntis.delete_confirm_title"),
      t("webuntis.delete_confirm_message"),
      [
        { text: t("untis.roomSearch.cancel"), style: "cancel" },
        {
          text: t("webuntis.delete_button"),
          style: "destructive",
          onPress: async () => {
            try {
              await deleteAllData();
              setHasWebUntisData(false);
              setUsername(null);
              Alert.alert(t("webuntis.delete_success_title"), t("webuntis.delete_success_message"));
            } catch {
              Alert.alert(t("webuntis.delete_error_title"), t("webuntis.delete_error_message"));
            }
          },
        },
      ],
    );
  };

  return (
    <SafeAreaView style={[s.safe, { backgroundColor: colors.background }]}>
      <ScrollView
        contentContainerStyle={s.content}
        showsVerticalScrollIndicator={false}
      >
        <Text style={[s.pageTitle, { color: colors.text }]}>{t("more.title")}</Text>

        {/* ── Features ── */}
        <SectionHeader label={t("more.features.title")} />
        <SettingsCard>
          <RowItem
            icon="newspaper-outline"
            label={t("news.title")}
            onPress={() => router.push("/news")}
            hideDivider
          />
        </SettingsCard>

        {/* ── Appearance ── */}
        <SectionHeader label={t("appearance.title")} />
        <SettingsCard>
          <View style={s.appearanceRow}>
            {APPEARANCE_OPTIONS.map((opt, idx) => (
              <Pressable
                key={opt.value}
                onPress={() => setColorSchemePreference(opt.value)}
                style={[
                  s.appearanceChip,
                  {
                    backgroundColor:
                      colorSchemePreference === opt.value
                        ? colors.primary
                        : colors.surface,
                    borderColor:
                      colorSchemePreference === opt.value
                        ? colors.primary
                        : colors.border,
                  },
                  idx === 0 && s.chipLeft,
                  idx === APPEARANCE_OPTIONS.length - 1 && s.chipRight,
                ]}
              >
                <Ionicons
                  name={opt.icon as never}
                  size={16}
                  color={colorSchemePreference === opt.value ? "#fff" : colors.text}
                />
                <Text
                  style={[
                    s.chipText,
                    {
                      color:
                        colorSchemePreference === opt.value ? "#fff" : colors.text,
                    },
                  ]}
                >
                  {t(opt.key)}
                </Text>
              </Pressable>
            ))}
          </View>
        </SettingsCard>

        {/* ── Primary Color ── */}
        <SectionHeader label={t("primaryColor.title")} />
        <SettingsCard>
          <View style={s.colorGrid}>
            {PRIMARY_COLORS.map((c) => (
              <Pressable
                key={c.value}
                style={[
                  s.colorDot,
                  { backgroundColor: c.value },
                  primaryColor === c.value && {
                    borderWidth: 3,
                    borderColor: colorScheme === "dark" ? "#fff" : "#000",
                  },
                ]}
                onPress={() => setPrimaryColor(c.value)}
              >
                {primaryColor === c.value && (
                  <Ionicons name="checkmark" size={18} color="#fff" />
                )}
              </Pressable>
            ))}
          </View>
        </SettingsCard>

        {/* ── Language ── */}
        <SectionHeader label={t("settings.language.title")} />
        <SettingsCard>
          <View style={s.langRow}>
            {LANGUAGES.map((lang, idx) => (
              <Pressable
                key={lang.code}
                onPress={() => setAppLanguage(lang.code)}
                style={[
                  s.langChip,
                  {
                    backgroundColor:
                      i18n.language === lang.code ? colors.primary : colors.surface,
                    borderColor:
                      i18n.language === lang.code ? colors.primary : colors.border,
                  },
                  idx === 0 && s.chipLeft,
                  idx === LANGUAGES.length - 1 && s.chipRight,
                ]}
              >
                <Text style={s.langFlag}>{lang.flag}</Text>
                <Text
                  style={[
                    s.chipText,
                    { color: i18n.language === lang.code ? "#fff" : colors.text },
                  ]}
                >
                  {lang.label}
                </Text>
              </Pressable>
            ))}
          </View>
        </SettingsCard>

        {/* ── Cookies ── */}
        <SectionHeader label={t("cookies.title")} />
        <SettingsCard>
          <CookieConsent />
        </SettingsCard>

        {/* ── WebUntis ── */}
        <SectionHeader label={t("webuntis.title")} />
        <SettingsCard>
          {hasWebUntisData ? (
            <>
              <RowItem
                icon="person-outline"
                label={t("webuntis.saved", { username: username ?? "" })}
                value={username ?? ""}
                hideDivider={false}
              />
              <RowItem
                icon="trash-outline"
                label={t("webuntis.delete_button")}
                onPress={handleDeleteWebUntisData}
                danger
                hideDivider
              />
            </>
          ) : (
            <RowItem
              icon="log-in-outline"
              label={t("webuntis.no_data")}
              onPress={() => router.push("/untis")}
              hideDivider
            />
          )}
        </SettingsCard>

        {/* ── Feedback ── */}
        <SectionHeader label={t("more.feedback.title")} />
        <SettingsCard>
          <RowItem
            icon="mail-outline"
            label={t("more.feedback.send")}
            onPress={() => Linking.openURL("mailto:feedback@oth-regensburg.de?subject=OTH%20App%20Feedback")}
            hideDivider={false}
          />
          <RowItem
            icon="bug-outline"
            label={t("more.feedback.report_bug")}
            onPress={() => Linking.openURL("https://github.com/oth-regensburg/oth-app/issues")}
            hideDivider
          />
        </SettingsCard>

        {/* ── About ── */}
        <SectionHeader label={t("about.title")} />
        <SettingsCard>
          <RowItem
            icon="information-circle-outline"
            label={t("about.version", { version: appVersion })}
            hideDivider={false}
          />
          <RowItem
            icon="document-text-outline"
            label={t("about.imprint")}
            onPress={() =>
              openLink(
                i18n.language === "en"
                  ? "https://www.oth-regensburg.de/en/imprint"
                  : "https://www.oth-regensburg.de/impressum",
                t("about.imprint"),
              )
            }
            hideDivider={false}
          />
          <RowItem
            icon="shield-checkmark-outline"
            label={t("about.privacy")}
            onPress={() =>
              Alert.alert(t("about.privacy"), t("about.privacy_text"), [
                { text: t("untis.roomSearch.cancel") },
              ])
            }
            hideDivider
          />
        </SettingsCard>
      </ScrollView>

      {/* In-app WebView modal */}
      <Modal
        visible={webViewUrl !== null}
        animationType="slide"
        presentationStyle="pageSheet"
        onRequestClose={() => setWebViewUrl(null)}
      >
        <SafeAreaView style={[s.modal, { backgroundColor: colors.background }]}>
          <View style={[s.modalHeader, { borderBottomColor: colors.border }]}>
            <Text style={[s.modalTitle, { color: colors.text }]} numberOfLines={1}>
              {webViewTitle}
            </Text>
            <TouchableOpacity onPress={() => setWebViewUrl(null)} hitSlop={{ top: 12, bottom: 12, left: 12, right: 12 }}>
              <Ionicons name="close" size={24} color={colors.text} />
            </TouchableOpacity>
          </View>
          {webViewUrl && (
            <WebView
              source={{ uri: webViewUrl }}
              startInLoadingState
              javaScriptEnabled
              domStorageEnabled
            />
          )}
        </SafeAreaView>
      </Modal>
    </SafeAreaView>
  );
}

const s = StyleSheet.create({
  safe: { flex: 1 },
  content: { paddingBottom: 40, paddingTop: Spacing.sm },
  pageTitle: {
    fontSize: FontSize.xxl,
    fontWeight: FontWeight.bold,
    marginHorizontal: Spacing.base,
    marginBottom: Spacing.xs,
    marginTop: Spacing.md,
  },
  appearanceRow: {
    flexDirection: "row",
    padding: Spacing.sm,
    gap: Spacing.xs,
  },
  appearanceChip: {
    flex: 1,
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "center",
    gap: Spacing.xs,
    paddingVertical: Spacing.sm + 2,
    borderRadius: Radius.md,
    borderWidth: StyleSheet.hairlineWidth,
  },
  langRow: {
    flexDirection: "row",
    padding: Spacing.sm,
    gap: Spacing.xs,
  },
  langChip: {
    flex: 1,
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "center",
    gap: Spacing.xs,
    paddingVertical: Spacing.sm + 2,
    borderRadius: Radius.md,
    borderWidth: StyleSheet.hairlineWidth,
  },
  langFlag: { fontSize: 18 },
  chipLeft: { borderRadius: Radius.md },
  chipRight: { borderRadius: Radius.md },
  chipText: {
    fontSize: FontSize.sm,
    fontWeight: FontWeight.semibold,
  },
  colorGrid: {
    flexDirection: "row",
    flexWrap: "wrap",
    gap: Spacing.md,
    padding: Spacing.base,
  },
  colorDot: {
    width: 44,
    height: 44,
    borderRadius: 22,
    alignItems: "center",
    justifyContent: "center",
  },
  modal: { flex: 1 },
  modalHeader: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "space-between",
    paddingHorizontal: Spacing.base,
    paddingVertical: Spacing.md,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  modalTitle: {
    fontSize: FontSize.md,
    fontWeight: FontWeight.semibold,
    flex: 1,
    marginRight: Spacing.sm,
  },
});
