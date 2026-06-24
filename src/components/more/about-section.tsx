import { WhatsNewModal } from "@/components/whats-new-modal";
import { FontSize, FontWeight, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import i18n from "@/i18n";
import {
  openUrlWithSystemBrowser,
  shouldAllowWebViewNavigation,
  shouldOpenInSystemBrowser,
} from "@/utils/url-opening";
import { Ionicons } from "@expo/vector-icons";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import {
  Alert,
  Modal,
  StyleSheet,
  Text,
  TouchableOpacity,
  View,
} from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { WebView } from "react-native-webview";
import appConfig from "../../app.json";
import { RowItem, SectionHeader, SettingsCard } from "./shared";

export function AboutSection() {
  const { colors } = useAppTheme();
  const { t } = useTranslation();
  const [webViewUrl, setWebViewUrl] = useState<string | null>(null);
  const [webViewTitle, setWebViewTitle] = useState<string>("");

  const appVersion = appConfig.expo.version;
  const [showWhatsNew, setShowWhatsNew] = useState(false);

  const openLink = async (url: string, title: string) => {
    if (shouldOpenInSystemBrowser(url)) {
      await openUrlWithSystemBrowser(url);
      return;
    }

    setWebViewTitle(title);
    setWebViewUrl(url);
  };

  return (
    <>
      <SectionHeader label={t("about.title")} />
      <SettingsCard>
        <RowItem
          icon="information-circle-outline"
          label={t("about.version", { version: appVersion })}
          hideDivider={false}
        />
        <RowItem
          icon="sparkles-outline"
          label={t("whatsNew.title")}
          onPress={() => setShowWhatsNew(true)}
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

      <WhatsNewModal
        visible={showWhatsNew}
        showFullHistory={true}
        onClose={() => setShowWhatsNew(false)}
      />

      <Modal
        visible={webViewUrl !== null}
        animationType="slide"
        presentationStyle="pageSheet"
        onRequestClose={() => setWebViewUrl(null)}
      >
        <SafeAreaView style={[s.modal, { backgroundColor: colors.background }]}>
          <View style={[s.modalHeader, { borderBottomColor: colors.border }]}>
            <Text
              style={[s.modalTitle, { color: colors.text }]}
              numberOfLines={1}
            >
              {webViewTitle}
            </Text>
            <TouchableOpacity
              onPress={() => setWebViewUrl(null)}
              hitSlop={{ top: 12, bottom: 12, left: 12, right: 12 }}
            >
              <Ionicons name="close" size={24} color={colors.text} />
            </TouchableOpacity>
          </View>
          {webViewUrl && (
            <WebView
              source={{ uri: webViewUrl }}
              startInLoadingState
              javaScriptEnabled
              domStorageEnabled
              onShouldStartLoadWithRequest={(request) =>
                shouldAllowWebViewNavigation(request.url, webViewUrl)
              }
            />
          )}
        </SafeAreaView>
      </Modal>
    </>
  );
}

const s = StyleSheet.create({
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
