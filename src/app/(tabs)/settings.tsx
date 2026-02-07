import { hasStoredCredentials, useWebUntisAuth } from "@/contexts/auth-context";
import {
  ColorSchemePreference,
  PRIMARY_COLORS,
  useAppTheme,
} from "@/contexts/theme-context";
import React, { useEffect, useState } from "react";
import {
  Alert,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import appConfig from "../../app.json";

const APPEARANCE_OPTIONS: { label: string; value: ColorSchemePreference }[] = [
  { label: "System", value: "system" },
  { label: "Light", value: "light" },
  { label: "Dark", value: "dark" },
];

export default function SettingsScreen() {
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

  useEffect(() => {
    checkWebUntisData();
  }, []);

  const checkWebUntisData = async () => {
    const { hasCredentials, username: name } = await hasStoredCredentials();
    setHasWebUntisData(hasCredentials);
    setUsername(name);
  };

  const handleDeleteWebUntisData = () => {
    Alert.alert(
      "Delete WebUntis Data",
      "This will delete your saved login credentials and course selection. You will need to login again.",
      [
        { text: "Cancel", style: "cancel" },
        {
          text: "Delete",
          style: "destructive",
          onPress: async () => {
            try {
              await deleteAllData();
              setHasWebUntisData(false);
              setUsername(null);
              Alert.alert(
                "Success",
                "WebUntis data has been deleted. Please login again in the WebUntis tab.",
              );
            } catch {
              Alert.alert("Error", "Failed to delete WebUntis data.");
            }
          },
        },
      ],
    );
  };

  const styles = createStyles(colors, colorScheme);
  const appVersion = appConfig?.expo?.version ?? "1.0.0";

  return (
    <SafeAreaView style={styles.container}>
      <ScrollView contentContainerStyle={styles.content}>
        <Text style={styles.pageTitle}>Settings</Text>

        {/* Appearance Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Appearance</Text>
          <Text style={styles.sectionDescription}>
            Choose light or dark mode
          </Text>
          <View style={styles.appearanceRow}>
            {APPEARANCE_OPTIONS.map((option) => (
              <Pressable
                key={option.value}
                style={[
                  styles.appearanceOption,
                  colorSchemePreference === option.value && {
                    backgroundColor: colors.primary,
                    borderColor: colors.primary,
                  },
                ]}
                onPress={() => setColorSchemePreference(option.value)}
              >
                <Text
                  style={[
                    styles.appearanceOptionText,
                    colorSchemePreference === option.value &&
                      styles.appearanceOptionTextSelected,
                  ]}
                >
                  {option.label}
                </Text>
              </Pressable>
            ))}
          </View>
        </View>

        {/* Primary Color Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Primary Color</Text>
          <Text style={styles.sectionDescription}>
            Choose a primary color for the app
          </Text>
          <View style={styles.colorGrid}>
            {PRIMARY_COLORS.map((color) => (
              <Pressable
                key={color.value}
                style={[
                  styles.colorOption,
                  { backgroundColor: color.value },
                  primaryColor === color.value && styles.colorOptionSelected,
                ]}
                onPress={() => setPrimaryColor(color.value)}
              >
                {primaryColor === color.value && (
                  <Text style={styles.checkmark}>✓</Text>
                )}
              </Pressable>
            ))}
          </View>
        </View>

        {/* WebUntis Data Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>WebUntis Data</Text>
          {hasWebUntisData ? (
            <>
              <Text style={styles.sectionDescription}>
                Login credentials are saved
                {username ? ` for user ${username}` : ""}
              </Text>
              <Pressable
                style={[styles.dangerButton, { borderColor: colors.error }]}
                onPress={handleDeleteWebUntisData}
              >
                <Text
                  style={[styles.dangerButtonText, { color: colors.error }]}
                >
                  Delete WebUntis Login Data
                </Text>
              </Pressable>
            </>
          ) : (
            <Text style={styles.sectionDescription}>
              No saved login data. Login in the WebUntis tab to save your
              credentials.
            </Text>
          )}
        </View>

        {/* About Section */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>About</Text>
          <Text style={styles.sectionDescription}>
            OTH App - Your companion for university life
          </Text>
          <Text style={styles.versionText}>Version {appVersion}</Text>

          <View style={styles.legalLinksContainer}>
            <Pressable
              style={styles.legalLink}
              onPress={() => {
                Alert.alert(
                  "Impressum",
                  "Informationen gemäß § 5 Telemediengesetz und § 55 Rundfunkstaatsvertrag\n\n" +
                    "Herausgeber\n" +
                    "Ostbayerische Technische Hochschule Regensburg\n" +
                    "Prüfeninger Str. 58\n" +
                    "93049 Regensburg\n" +
                    "Telefon +49 (0) 941 943 02\n" +
                    "Telefax +49 (0) 941 943 – 1422\n" +
                    "E-Mail: praesident@oth-regensburg.de\n" +
                    "Internet: www.oth-regensburg.de\n" +
                    "USt-ID-Nr.: DE 250211285\n\n" +
                    "Design und Programmierung\n" +
                    "Fakultät Informatik und Mathematik\n" +
                    "Ostbayerische Technische Hochschule Regensburg\n\n" +
                    "Rechtsform\n" +
                    "Die Ostbayerische Technische Hochschule Regensburg ist eine Körperschaft des öffentlichen Rechts gemäß Art. 11 Abs. 1 Satz 1 Bayerisches Hochschulgesetz.\n" +
                    "Sie nimmt eigene Angelegenheiten als Körperschaft (Körperschaftsangelegenheiten), staatliche Angelegenheitenals staatliche Einrichtung wahr – Art. 12 Abs. 1 Bayerisches Hochschulgesetz.\n\n" +
                    "Vertretungsberechtigte Person\n" +
                    "Die Ostbayerische Technische Hochschule Regensburg wird vom Vorsitzenden der Hochschulleitung, Herrn Präsident Prof. Dr. Ralph Schneider, gesetzlich vertreten.\n\n" +
                    "Aufsichtsbehörde\n" +
                    "Bayerisches Staatsministerium für Wissenschaft und Kunst\n" +
                    "Salvatorstraße 2\n" +
                    "80333 München\n" +
                    "Internet: https://www.stmwk.bayern.de/\n" +
                    "Die Aufsichtsbefugnisse des Staatsministeriums ergeben sich aus den Einzelbestimmungen des BayHSchG.\n\n" +
                    "Verantwortlicher im Sinne des § 55 Abs. 2 Rundfunkstaatsvertrag\n" +
                    "Verantwortlicher im Sinne des § 55 Abs. 2 Rundfunkstaatsvertrag ist der Präsident, Herr Prof. Dr. Ralph Schneider. Für namentliche oder mit einem gesonderten Impressum gekennzeichnete Beiträge/Seiten liegt die Verantwortung gem. § 55 Abs.2 Rundfunkstaatsvertrag bei den jeweiligen Autorinnen und Autoren. In jedem Fall lautet die Anschrift Ostbayerische Technische Hochschule Regensburg, Prüfeninger Str. 58, 93049 Regensburg\n\n" +
                    "Haftungsausschluss\n" +
                    "Die Ostbayerische Technische Hochschule hat alle in ihrem Bereich bereitgestellten Informationen nach bestem Wissen und Gewissen erarbeitet und geprüft. Es wird jedoch keine Gewähr für die Aktualität, Richtigkeit, Vollständigkeit oder Qualität und jederzeitige Verfügbarkeit der bereit gestellten Informationen übernommen. Unbeschadet der Regelungen des § 675 Absatz 2 BGB gilt für das bereitgestellte Informationsangebot Folgendes:\n" +
                    "Es wird nicht gehaftet für Schäden, die durch die Nutzung oder Nichtnutzung der in der App angebotenen Informationen der Ostbayerischen Technischen Hochschule Regensburg entstehen. Der Haftungsausschluss gilt nicht, soweit die Vorschriften des § 839 BGB (Haftung bei Amtspflichtverletzung) einschlägig sind. Für etwaige Schäden, die beim Aufrufen oder Herunterladen von Daten durch Computerviren oder der Installation oder Nutzung von Software verursacht werden, wird nicht gehaftet. Namentlich gekennzeichnete Internetseiten geben die Auffassungen und Erkenntnisse der abfassenden Personen wieder. Die Ostbayerische Technische Hochschule behält es sich ausdrücklich vor, einzelne Webseiten oder das gesamte Angebot ohne gesonderte Ankündigung zu verändern, zu ergänzen, zu löschen oder die Veröffentlichung zeitweise oder endgültig einzustellen.\n\n" +
                    "Urheberrecht\n" +
                    "Die durch die Seitenbetreiber erstellten Inhalte und Werke auf diesen Seiten unterliegen dem deutschen Urheberrecht. Die Vervielfältigung, Bearbeitung, Verbreitung und jede Art der Verwertung außerhalb der Grenzen des Urheberrechtes bedürfen der schriftlichen Zustimmung des jeweiligen Autors bzw. Erstellers. Downloads und Kopien dieser Seite sind nur für den privaten, nicht kommerziellen Gebrauch gestattet.\n" +
                    "Soweit die Inhalte auf dieser Seite nicht vom Betreiber erstellt wurden, werden die Urheberrechte Dritter beachtet. Insbesondere werden Inhalte Dritter als solche gekennzeichnet. Sollten Sie trotzdem auf eine Urheberrechtsverletzung aufmerksam werden, bitten wir um einen entsprechenden Hinweis. BeiBekanntwerden von Rechtsverletzungen werden wir derartige Inhalte umgehend entfernen.",
                  [{ text: "OK" }],
                );
              }}
            >
              <Text style={[styles.legalLinkText, { color: colors.primary }]}>
                Impressum
              </Text>
            </Pressable>

            <Pressable
              style={styles.legalLink}
              onPress={() => {
                Alert.alert("Datenschutzerklärung", "todo", [{ text: "OK" }]);
              }}
            >
              <Text style={[styles.legalLinkText, { color: colors.primary }]}>
                Datenschutzerklärung
              </Text>
            </Pressable>
          </View>
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

const createStyles = (
  colors: ReturnType<typeof useAppTheme>["colors"],
  colorScheme: "light" | "dark",
) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    content: {
      padding: 20,
    },
    pageTitle: {
      fontSize: 32,
      fontWeight: "bold",
      color: colors.text,
      marginBottom: 24,
    },
    section: {
      marginBottom: 32,
      backgroundColor: colors.cardBackground,
      padding: 16,
      borderRadius: 12,
      borderWidth: colorScheme === "light" ? 1 : 0,
      borderColor: colors.border,
    },
    sectionTitle: {
      fontSize: 18,
      fontWeight: "600",
      color: colors.text,
      marginBottom: 8,
    },
    sectionDescription: {
      fontSize: 14,
      color: colors.textSecondary,
      marginBottom: 16,
    },
    colorGrid: {
      flexDirection: "row",
      flexWrap: "wrap",
      gap: 12,
    },
    colorOption: {
      width: 48,
      height: 48,
      borderRadius: 24,
      justifyContent: "center",
      alignItems: "center",
    },
    colorOptionSelected: {
      borderWidth: 3,
      borderColor: colorScheme === "dark" ? "#FFFFFF" : "#000000",
    },
    checkmark: {
      color: "#FFFFFF",
      fontSize: 20,
      fontWeight: "bold",
      textShadowColor: "rgba(0, 0, 0, 0.5)",
      textShadowOffset: { width: 1, height: 1 },
      textShadowRadius: 2,
    },
    appearanceRow: {
      flexDirection: "row",
      gap: 12,
    },
    appearanceOption: {
      flex: 1,
      paddingVertical: 12,
      paddingHorizontal: 16,
      borderRadius: 8,
      borderWidth: 1,
      borderColor: colors.border,
      alignItems: "center",
    },
    appearanceOptionText: {
      fontSize: 14,
      fontWeight: "600",
      color: colors.text,
    },
    appearanceOptionTextSelected: {
      color: "#FFFFFF",
    },
    dangerButton: {
      paddingVertical: 12,
      paddingHorizontal: 16,
      borderRadius: 8,
      borderWidth: 1,
      alignItems: "center",
    },
    dangerButtonText: {
      fontSize: 16,
      fontWeight: "600",
    },
    versionText: {
      fontSize: 14,
      color: colors.textSecondary,
      marginBottom: 16,
    },
    legalLinksContainer: {
      gap: 8,
      marginTop: 8,
    },
    legalLink: {
      paddingVertical: 8,
    },
    legalLinkText: {
      fontSize: 14,
      fontWeight: "500",
      textDecorationLine: "underline",
    },
  });
