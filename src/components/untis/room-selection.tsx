import type { BuildingCode } from "@/config/buildings";
import { BUILDINGS, BUILDINGS_MAP } from "@/config/buildings";
import { useAppTheme } from "@/contexts/theme-context";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import {
  View,
  Text,
  Pressable,
  Modal,
  ScrollView,
  StyleSheet,
} from "react-native";

export type RoomSelectionProps = {
  selectedBuilding: BuildingCode;
  onBuildingSelected: (code: BuildingCode) => void;
};

export function RoomSelection({
  selectedBuilding,
  onBuildingSelected,
}: RoomSelectionProps) {
  const { t } = useTranslation();
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const [isVisible, setIsVisible] = useState(false);
  return (
    <>
      <Text style={styles.label}>{t("untis.roomSearch.building")}</Text>
      <Pressable style={styles.pickerButton} onPress={() => setIsVisible(true)}>
        <Text style={styles.pickerButtonText}>
          {t(BUILDINGS_MAP[selectedBuilding].label)}
        </Text>
      </Pressable>

      <Modal
        visible={isVisible}
        transparent
        animationType="slide"
        onRequestClose={() => setIsVisible(false)}
      >
        <Pressable
          style={styles.modalOverlay}
          onPress={() => setIsVisible(false)}
        >
          <View style={styles.modalContent}>
            <Text style={styles.modalTitle}>
              {t("untis.roomSearch.select_building")}
            </Text>
            <ScrollView style={styles.buildingList}>
              {BUILDINGS.map(({ code, label }) => (
                <Pressable
                  key={code || "all"}
                  style={[
                    styles.buildingItem,
                    selectedBuilding === code && styles.buildingItemSelected,
                  ]}
                  onPress={() => {
                    onBuildingSelected(code);
                    setIsVisible(false);
                  }}
                >
                  <Text
                    style={[
                      styles.buildingItemText,
                      selectedBuilding === code &&
                        styles.buildingItemTextSelected,
                    ]}
                  >
                    {t(label)}
                  </Text>
                </Pressable>
              ))}
            </ScrollView>
            <Pressable
              style={styles.modalCloseButton}
              onPress={() => setIsVisible(false)}
            >
              <Text style={styles.modalCloseButtonText}>
                {t("untis.roomSearch.cancel")}
              </Text>
            </Pressable>
          </View>
        </Pressable>
      </Modal>
    </>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    label: {
      fontSize: 14,
      color: colors.textSecondary,
      marginBottom: 8,
      marginTop: 12,
    },
    pickerButton: {
      height: 48,
      borderColor: colors.border,
      borderWidth: 1,
      borderRadius: 8,
      backgroundColor: colors.surface,
      justifyContent: "center",
      paddingHorizontal: 16,
    },
    pickerButtonText: {
      fontSize: 16,
      color: colors.text,
    },
    modalOverlay: {
      flex: 1,
      backgroundColor: "rgba(0, 0, 0, 0.5)",
      justifyContent: "flex-end",
    },
    modalContent: {
      backgroundColor: colors.surface,
      borderTopLeftRadius: 20,
      borderTopRightRadius: 20,
      paddingTop: 20,
      paddingBottom: 34,
      maxHeight: "70%",
    },
    modalTitle: {
      fontSize: 18,
      fontWeight: "600",
      color: colors.text,
      textAlign: "center",
      marginBottom: 16,
    },
    modalCloseButton: {
      marginTop: 16,
      marginHorizontal: 20,
      paddingVertical: 14,
      borderRadius: 8,
      backgroundColor: colors.border,
      alignItems: "center",
    },
    modalCloseButtonText: {
      fontSize: 16,
      color: colors.text,
      fontWeight: "500",
    },
    buildingList: {
      maxHeight: 400,
    },
    buildingItem: {
      paddingVertical: 14,
      paddingHorizontal: 20,
      borderBottomWidth: 1,
      borderBottomColor: colors.border,
    },
    buildingItemSelected: {
      backgroundColor: colors.primary + "20",
    },
    buildingItemText: {
      fontSize: 16,
      color: colors.text,
    },
    buildingItemTextSelected: {
      color: colors.primary,
      fontWeight: "600",
    },
  });
