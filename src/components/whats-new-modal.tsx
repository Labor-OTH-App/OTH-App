import type { ChangelogEntry } from "@/config/changelog";
import { APP_CHANGELOG } from "@/config/changelog";
import AsyncStorage from "@react-native-async-storage/async-storage";
import { useTheme } from "@react-navigation/native";
import { useQuery } from "@tanstack/react-query";
import React, { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import {
  Modal,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from "react-native";

type WhatsNewModalProps = {
  visible: boolean;
  onClose: () => void;
  showFullHistory?: boolean;
};

export function WhatsNewModal({
  visible,
  onClose,
  showFullHistory,
}: WhatsNewModalProps) {
  const { t, i18n } = useTranslation();
  const { colors } = useTheme();
  const [versionsToDisplay, setVersionsToDisplay] = useState<ChangelogEntry[]>(
    [],
  );

  const { data: lastSeen } = useQuery({
    queryKey: ["lastSeenVersion"],
    queryFn: async () => {
      try {
        return await AsyncStorage.getItem("lastSeenVersion");
      } catch {
        return null;
      }
    },
    enabled: visible && !showFullHistory,
  });

  useEffect(() => {
    if (showFullHistory) {
      setVersionsToDisplay(APP_CHANGELOG);
      return;
    }

    if (visible && lastSeen !== undefined) {
      if (!lastSeen) {
        // Fresh install: just show the latest release features
        setVersionsToDisplay([APP_CHANGELOG[0]]);
        return;
      }

      const index = APP_CHANGELOG.findIndex(
        (entry) => entry.version === lastSeen,
      );

      if (index > 0) {
        // Opened after an update: Show skipped versions
        setVersionsToDisplay(APP_CHANGELOG.slice(0, index));
      } else {
        // Opened from Settings (index 0) or version unknown (index -1): Show all
        setVersionsToDisplay(APP_CHANGELOG);
      }
    }
  }, [visible, lastSeen, showFullHistory]);

  const currentLang = i18n.language === "de" ? "de" : "en";

  return (
    <Modal
      visible={visible}
      animationType="slide"
      transparent={true}
      onRequestClose={onClose}
    >
      <View style={styles.centeredView}>
        <View style={[styles.modalView, { backgroundColor: colors.card }]}>
          <Text style={[styles.modalText, { color: colors.text }]}>
            {t("whatsNew.title")}
          </Text>
          <ScrollView style={styles.scrollView}>
            {versionsToDisplay.map((entry) => (
              <View key={entry.version} style={styles.versionContainer}>
                <Text style={[styles.versionTitle, { color: colors.text }]}>
                  v{entry.version}
                </Text>
                {entry.changes[currentLang].map((change, idx) => (
                  <Text
                    key={idx}
                    style={[styles.messageText, { color: colors.text }]}
                  >
                    • {change}
                  </Text>
                ))}
              </View>
            ))}
          </ScrollView>
          <View style={styles.buttonContainer}>
            <Pressable
              style={[styles.button, { backgroundColor: colors.primary }]}
              onPress={onClose}
            >
              <Text style={styles.textStyle}>{t("whatsNew.close")}</Text>
            </Pressable>
          </View>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  centeredView: {
    flex: 1,
    justifyContent: "center",
    alignItems: "center",
    backgroundColor: "rgba(0, 0, 0, 0.5)",
  },
  modalView: {
    margin: 20,
    borderRadius: 20,
    padding: 35,
    alignItems: "center",
    shadowColor: "#000",
    shadowOffset: {
      width: 0,
      height: 2,
    },
    shadowOpacity: 0.25,
    shadowRadius: 4,
    elevation: 5,
    width: "80%",
    maxHeight: "80%",
  },
  scrollView: {
    width: "100%",
    marginBottom: 20,
  },
  buttonContainer: {
    flexDirection: "row",
    justifyContent: "center",
    width: "100%",
  },
  button: {
    borderRadius: 10,
    padding: 10,
    elevation: 2,
    minWidth: 100,
  },
  textStyle: {
    color: "white",
    fontWeight: "bold",
    textAlign: "center",
  },
  modalText: {
    marginBottom: 15,
    textAlign: "center",
    fontWeight: "bold",
    fontSize: 20,
  },
  versionContainer: {
    marginBottom: 16,
  },
  versionTitle: {
    fontSize: 18,
    fontWeight: "bold",
    marginBottom: 8,
  },
  messageText: {
    fontSize: 16,
    lineHeight: 24,
    marginBottom: 4,
  },
});
