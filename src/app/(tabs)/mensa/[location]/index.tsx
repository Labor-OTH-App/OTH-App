import { type DropdownItem, ITEMS_BY_KEY } from "@/components/mensa/locations";
import { MensaHeaderLink } from "@/components/mensa/mensa-header";
import {
  hoursHref,
  MensaDefaultRedirect,
  MensaScreen,
  menuHref,
  useMensaLocation,
} from "@/components/mensa/mensa-screen";
import { MensaWebView } from "@/components/mensa/mensa-webview";
import { getMenuScripts } from "@/components/mensa/webview-scripts";
import { useAppTheme } from "@/contexts/theme-context";
import i18n from "@/i18n";
import { useTranslation } from "react-i18next";
import { StyleSheet, Text, View } from "react-native";

export default function MensaMenuScreen() {
  const location = useMensaLocation();

  if (!location) {
    return <MensaDefaultRedirect />;
  }

  return (
    <MensaScreen
      location={location}
      hrefFor={menuHref}
      action={<MensaHeaderLink href={hoursHref(location)} label="🕒" />}
    >
      <MenuContent item={ITEMS_BY_KEY[location]} />
    </MensaScreen>
  );
}

function MenuContent({ item }: { item: DropdownItem }) {
  if (!item.url) {
    return <NoMenu text={item.noMenuText ?? "mensa.no_menu"} />;
  }

  const { injectedJavaScript, injectedJavaScriptBeforeContentLoaded } =
    getMenuScripts();

  const uri = `${item.url}&lang=${i18n.language}`;

  return (
    <MensaWebView
      uri={uri}
      injectedJavaScript={injectedJavaScript}
      injectedJavaScriptBeforeContentLoaded={
        injectedJavaScriptBeforeContentLoaded
      }
    />
  );
}

function NoMenu({ text }: { text: string }) {
  const { t } = useTranslation();
  const { colors } = useAppTheme();
  const styles = createStyles(colors);

  return (
    <View style={styles.cafeteContainer}>
      <Text style={styles.cafeteText}>{t(text)}</Text>
    </View>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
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
  });
