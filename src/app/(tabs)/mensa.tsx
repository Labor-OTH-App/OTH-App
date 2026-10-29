import type { MENSA_INFO_DE } from "@/config/mensa";
import { MENSA, getMensaInfoUrl } from "@/config/mensa";
import { useAppTheme } from "@/contexts/theme-context";
import i18n from "@/i18n";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import {
  Image,
  Platform,
  Pressable,
  StyleSheet,
  Text,
  View,
} from "react-native";
import { WebView } from "react-native-webview";

export const options = {
  title: i18n.t("tabs.mensa"),
  tabBarIcon: ({ color }: { color: string }) => (
    <Image
      source={require("../../assets/icons/nav_menu/mensa.png")}
      style={{ width: 28, height: 28, tintColor: color }}
    />
  ),
};

type DropdownSection = {
  label: string;
  items: DropdownItem[];
};

type InfoKey = keyof typeof MENSA_INFO_DE;

type DropdownItem = {
  key: LocationKey;
  label: string;
  infoUrl: InfoKey;
  url?: string;
};

type LocationKey =
  | "seyboth"
  | "seyboth_evening"
  | "cafeteria_pruefening"
  | "cafeteria_maschinenbau"
  | "cafeteria_seyboth"
  | "cafeteria_architektur";

// Injected JavaScript to restyle the menu page; needs <head> to exist
const MENU_STYLE_JS = `
  var style = document.createElement('style');
  style.innerHTML = \`body { margin: 0 !important; padding: 0 !important; font-size:clamp(16px, 1.3em, 22px); }
    .panel { display: grid !important; grid-template-columns: repeat(3, 1fr); padding: 20px 0 80px 0; }
    .paItCo-width-5, .paItCo-width-6 { width: auto !important; }
    .panel_item { height: auto !important; padding: 20px 0px 20px 0px; border: 1px solid #ccc; }
    td.ph { font-size:clamp(16px, 1.3em, 22px) }
    table.legende td, td.icontext { font-size:clamp(16px, 1.3em, 22px); }\`;
  document.getElementsByTagName('head')[0].appendChild(style);
`;

// Injected JavaScript to set the viewport meta tag for iOS WebView
const VIEWPORT_JS = `
  (function() {
    var content = 'width=762, user-scalable=yes';
    function apply() {
      var meta = document.querySelector('meta[name="viewport"]');
      if (!meta) {
        meta = document.createElement('meta');
        meta.setAttribute('name', 'viewport');
        (document.head || document.documentElement).appendChild(meta);
      }
      if (meta.getAttribute('content') !== content) {
        meta.setAttribute('content', content);
      }
    }
    apply();
    var obs = new MutationObserver(apply);
    obs.observe(document, { childList: true, subtree: true, attributes: true });
    document.addEventListener('DOMContentLoaded', function() {
      apply();
      obs.disconnect();
      ${MENU_STYLE_JS}
    });
  })();
  true;
`;

// Android WebView has issues with the viewport meta tag, so we need to inject it after the page has loaded
const ANDROID_VIEWPORT_JS = `
  var meta = document.querySelector('meta[name="viewport"]');
  if (!meta) {
    meta = document.createElement('meta');
    meta.setAttribute('name', 'viewport');
    document.getElementsByTagName('head')[0].appendChild(meta);
  }
  meta.setAttribute('content', 'width=762, shrink-to-fit=yes, user-scalable=yes');
  ${MENU_STYLE_JS}
`;

const LOCATIONS = [
  {
    label: "mensa.groups.mensa",
    items: [
      {
        key: "seyboth",
        label: "mensa.locations.seyboth",
        url: MENSA.SEYBOTH,
        infoUrl: "SEYBOTH_MENSA",
      },
      {
        key: "seyboth_evening",
        label: "mensa.locations.seyboth_evening",
        url: MENSA.SEYBOTH_EVENING,
        infoUrl: "SEYBOTH_MENSA",
      },
    ],
  },
  {
    label: "mensa.groups.cafeteria",
    items: [
      {
        key: "cafeteria_pruefening",
        label: "mensa.locations.cafeteria_pruefening",
        url: MENSA.PRUEFENING,
        infoUrl: "PRUEFENING",
      },
      {
        key: "cafeteria_maschinenbau",
        label: "mensa.locations.cafeteria_maschinenbau",
        url: MENSA.MASCHINENBAU,
        infoUrl: "MASCHINENBAU",
      },
      {
        key: "cafeteria_seyboth",
        label: "mensa.locations.cafeteria_seyboth",
        infoUrl: "SEYBOTH_CAFETE",
      },
      {
        key: "cafeteria_architektur",
        label: "mensa.locations.cafeteria_architektur",
        infoUrl: "ARCHITEKTUR",
      },
    ],
  },
] as const satisfies DropdownSection[];

export default function MensaScreen() {
  const { t } = useTranslation();
  const [dropdownOpen, setDropdownOpen] = useState(false);
  const { colors } = useAppTheme();
  const [hasError, setHasError] = useState(false);
  const [webViewKey, setWebViewKey] = useState(0);

  const [location, setLocation] = useState<LocationKey>("seyboth");
  const [showHours, setShowHours] = useState(false);

  const flatItems = LOCATIONS.reduce<DropdownItem[]>(
    (acc, s) => acc.concat(s.items),
    [],
  );

  const ITEMS_BY_KEY = flatItems.reduce<Record<LocationKey, DropdownItem>>(
    (acc, item) => {
      acc[item.key] = item;
      return acc;
    },
    {} as Record<LocationKey, DropdownItem>,
  );

  const {
    label: currentLabel,
    url: currentUrl,
    infoUrl,
  } = ITEMS_BY_KEY[location];
  const uri = currentUrl ? `${currentUrl}&lang=${i18n.language}` : null;
  const infoUri = getMensaInfoUrl(infoUrl);
  const styles = createStyles(colors);

  const handleSelect = (key: LocationKey) => {
    setLocation(key);
    setHasError(false);
    setDropdownOpen(false);
  };

  return (
    <View style={styles.container}>
      <View style={styles.dropdownRow}>
        <Pressable
          onPress={() => setDropdownOpen((o) => !o)}
          style={({ pressed }) => [
            styles.dropdownButton,
            pressed && styles.dropdownItemPressed,
          ]}
        >
          <Text style={styles.dropdownLabel}>{t(currentLabel)}</Text>
          <Text style={[styles.chevron, dropdownOpen && styles.chevronUp]}>
            ▾
          </Text>
        </Pressable>
        <Pressable
          onPress={() => setShowHours((v) => !v)}
          style={({ pressed }) => [
            styles.infoButton,
            pressed && styles.dropdownItemPressed,
          ]}
        >
          <Text style={styles.infoButtonText}>{showHours ? "✕" : "🕒"}</Text>
        </Pressable>

        {dropdownOpen && (
          <View style={styles.dropdownList}>
            {LOCATIONS.map(({ label, items }) => (
              <View key={label}>
                <View style={styles.sectionHeader}>
                  <Text style={styles.sectionHeaderText}>{t(label)}</Text>
                </View>
                {items.map(({ key, label: itemLabel }) => (
                  <Pressable
                    key={key}
                    onPress={() => handleSelect(key)}
                    style={({ pressed }) => [
                      styles.dropdownItem,
                      key === location && styles.dropdownItemActive,
                      pressed && styles.dropdownItemPressed,
                    ]}
                  >
                    <Text
                      style={[
                        styles.dropdownItemText,
                        key === location && styles.dropdownItemTextActive,
                      ]}
                    >
                      {t(itemLabel)}
                    </Text>
                    {key === location && (
                      <Text style={styles.checkmark}>✓</Text>
                    )}
                  </Pressable>
                ))}
              </View>
            ))}
          </View>
        )}
      </View>

      {hasError ? (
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
      ) : showHours ? (
        <WebView
          key={webViewKey}
          source={{ uri: infoUri }}
          startInLoadingState
          javaScriptEnabled
          domStorageEnabled
          onError={() => setHasError(true)}
          onHttpError={() => setHasError(true)}
          injectedJavaScript={`
            var meta = document.querySelector('meta[name="viewport"]');
            if (!meta) {
              meta = document.createElement('meta');
              meta.setAttribute('name', 'viewport');
              document.getElementsByTagName('head')[0].appendChild(meta);
            }

            var style = document.createElement('style');
            style.innerHTML = \`
              .sketchwrap_top { display: none !important; }
              .content_main_left {display: none !important;}
              .top_menu {display: none !important;}
              main .content_main { padding-top:18px;}\`;
            document.getElementsByTagName('head')[0].appendChild(style);
            true;
          `}
        />
      ) : uri === null ? (
        location === "cafeteria_architektur" ? (
          <View style={styles.cafeteContainer}>
            <Text style={styles.cafeteText}>{t("mensa.architektur_menu")}</Text>
          </View>
        ) : (
          <View style={styles.cafeteContainer}>
            <Text style={styles.cafeteText}>{t("mensa.no_menu")}</Text>
          </View>
        )
      ) : (
        <WebView
          key={webViewKey}
          source={{ uri }}
          injectedJavaScriptBeforeContentLoaded={
            Platform.OS === "ios" ? VIEWPORT_JS : undefined
          }
          startInLoadingState
          javaScriptEnabled
          domStorageEnabled
          onError={() => setHasError(true)}
          onHttpError={() => setHasError(true)}
          injectedJavaScript={`
            ${Platform.OS === "android" ? ANDROID_VIEWPORT_JS : ""}
            true;
          `}
        />
      )}
    </View>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    dropdownRow: {
      flexDirection: "row",
      alignItems: "stretch",
      padding: 8,
      gap: 8,
      backgroundColor: colors.headerBackground,
    },
    dropdownButton: {
      flex: 1,
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      paddingVertical: 10,
      paddingHorizontal: 14,
      borderRadius: 8,
      backgroundColor: colors.primary,
    },
    dropdownItemPressed: {
      opacity: 0.9,
    },
    dropdownLabel: {
      color: "#fff",
      fontWeight: "600",
      fontSize: 15,
    },
    chevron: {
      color: "#fff",
      fontSize: 24,
    },
    chevronUp: {
      transform: [{ rotate: "180deg" }],
    },
    dropdownList: {
      position: "absolute",
      top: 56,
      left: 8,
      right: 8,
      zIndex: 100,
      backgroundColor: colors.surface,
      borderRadius: 8,
      overflow: "hidden",
      shadowColor: "#000",
      shadowOffset: { width: 0, height: 2 },
      shadowOpacity: 0.12,
      shadowRadius: 4,
      elevation: 10,
    },
    dropdownItem: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      paddingVertical: 12,
      paddingHorizontal: 16,
      borderBottomWidth: StyleSheet.hairlineWidth,
      borderBottomColor: colors.background,
    },
    dropdownItemActive: {
      backgroundColor: colors.primary + "22",
    },
    dropdownItemText: {
      color: colors.text,
      fontWeight: "600",
    },
    dropdownItemTextActive: {
      color: colors.primary,
    },
    cafeteContainer: {
      flex: 1,
      justifyContent: "center",
      alignItems: "center",
      padding: 20,
    },
    cafeteText: {
      fontSize: 16,
      textAlign: "center",
      marginBottom: 16,
      color: colors.text,
    },
    checkmark: {
      color: colors.primary,
    },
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
    sectionHeader: {
      paddingVertical: 6,
      paddingHorizontal: 16,
      backgroundColor: colors.background,
    },
    sectionHeaderText: {
      fontSize: 11,
      fontWeight: "700",
      letterSpacing: 0.8,
      textTransform: "uppercase",
      color: colors.primary,
    },
    infoButton: {
      alignSelf: "stretch",
      justifyContent: "center",
      alignItems: "center",
      paddingHorizontal: 12,
      backgroundColor: colors.primary,
      borderRadius: 8,
      width: 48,
    },
    infoButtonText: {
      color: "#fff",
      fontSize: 16,
    },
  });
