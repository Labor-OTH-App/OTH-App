import { useAppTheme } from "@/contexts/theme-context";
import { Ionicons } from "@expo/vector-icons";
import { useTranslation } from "react-i18next";
import { Modal, Pressable, StyleSheet, Text, View } from "react-native";

type NotificationPrimerModalProps = {
  visible: boolean;
  onAccept: () => void;
  onDecline: () => void;
};

export function NotificationPrimerModal({
  visible,
  onAccept,
  onDecline,
}: NotificationPrimerModalProps) {
  const { colors } = useAppTheme();
  const { t } = useTranslation();

  return (
    <Modal
      visible={visible}
      animationType="slide"
      transparent={true}
      onRequestClose={onDecline}
    >
      <View style={styles.centeredView}>
        <View
          style={[styles.modalView, { backgroundColor: colors.cardBackground }]}
        >
          <View style={styles.iconContainer}>
            <Ionicons
              name="notifications-outline"
              size={48}
              color={colors.primary}
            />
          </View>

          <Text style={[styles.title, { color: colors.text }]}>
            {t("notificationPrimer.title", {
              defaultValue: "Stay up to date",
            })}
          </Text>

          <Text style={[styles.description, { color: colors.textSecondary }]}>
            {t("notificationPrimer.description", {
              defaultValue:
                "Get notified about mensa menus, campus news, events and more.",
            })}
          </Text>

          <View style={styles.buttonContainer}>
            <Pressable
              style={[styles.button, { backgroundColor: colors.primary }]}
              onPress={onAccept}
            >
              <Text style={styles.buttonTextLight}>
                {t("notificationPrimer.accept", {
                  defaultValue: "Enable notifications",
                })}
              </Text>
            </Pressable>

            <Pressable style={styles.declineButton} onPress={onDecline}>
              <Text
                style={[styles.declineText, { color: colors.textSecondary }]}
              >
                {t("notificationPrimer.decline", {
                  defaultValue: "Not now",
                })}
              </Text>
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
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.25,
    shadowRadius: 4,
    elevation: 5,
    width: "80%",
  },
  iconContainer: {
    marginBottom: 16,
  },
  title: {
    fontSize: 20,
    fontWeight: "bold",
    textAlign: "center",
    marginBottom: 12,
  },
  description: {
    fontSize: 16,
    lineHeight: 22,
    textAlign: "center",
    marginBottom: 24,
  },
  buttonContainer: {
    width: "100%",
    alignItems: "center",
    gap: 12,
  },
  button: {
    borderRadius: 10,
    paddingVertical: 12,
    paddingHorizontal: 24,
    elevation: 2,
    width: "100%",
    alignItems: "center",
  },
  buttonTextLight: {
    color: "white",
    fontWeight: "bold",
    fontSize: 16,
  },
  declineButton: {
    paddingVertical: 8,
  },
  declineText: {
    fontSize: 14,
  },
});
