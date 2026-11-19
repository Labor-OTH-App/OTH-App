import type { BuildingCode } from "@/config/buildings";
import { BUILDINGS, BUILDINGS_MAP } from "@/config/buildings";
import { RowItem, SecondaryButton } from "@/components/ui/shared";
import { FontSize, FontWeight, Radius, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import {
  Modal,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from "react-native";

export type RoomSelectionProps = {
  selectedBuilding: BuildingCode;
  onBuildingSelected: (code: BuildingCode) => void;
  hideDivider?: boolean;
};

export function RoomSelection({
  selectedBuilding,
  onBuildingSelected,
  hideDivider,
}: RoomSelectionProps) {
  const { t } = useTranslation();
  const { colors } = useAppTheme();
  const [isVisible, setIsVisible] = useState(false);
  return (
    <>
      <RowItem
        label={t("untis.roomSearch.building")}
        value={t(BUILDINGS_MAP[selectedBuilding].label)}
        hideDivider={hideDivider}
        onPress={() => setIsVisible(true)}
      />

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
          <View
            style={[
              styles.modalContent,
              { backgroundColor: colors.cardBackground },
            ]}
          >
            <Text style={[styles.modalTitle, { color: colors.text }]}>
              {t("untis.roomSearch.select_building")}
            </Text>
            <ScrollView style={styles.buildingList}>
              {BUILDINGS.map(({ code, label }) => {
                const selected = selectedBuilding === code;
                return (
                  <Pressable
                    key={code || "all"}
                    style={[
                      styles.buildingItem,
                      { borderBottomColor: colors.border },
                      selected && { backgroundColor: colors.surface },
                    ]}
                    onPress={() => {
                      onBuildingSelected(code);
                      setIsVisible(false);
                    }}
                  >
                    <Text
                      style={[
                        styles.buildingItemText,
                        { color: selected ? colors.primary : colors.text },
                        selected && styles.buildingItemTextSelected,
                      ]}
                    >
                      {t(label)}
                    </Text>
                  </Pressable>
                );
              })}
            </ScrollView>
            <View style={styles.closeWrap}>
              <SecondaryButton
                label={t("untis.roomSearch.cancel")}
                onPress={() => setIsVisible(false)}
              />
            </View>
          </View>
        </Pressable>
      </Modal>
    </>
  );
}

const styles = StyleSheet.create({
  modalOverlay: {
    flex: 1,
    backgroundColor: "rgba(0, 0, 0, 0.4)",
    justifyContent: "flex-end",
  },
  modalContent: {
    borderTopLeftRadius: Radius.xl,
    borderTopRightRadius: Radius.xl,
    paddingTop: Spacing.lg,
    paddingBottom: Spacing.xxl,
    maxHeight: "70%",
  },
  modalTitle: {
    fontSize: FontSize.md,
    fontWeight: FontWeight.semibold,
    textAlign: "center",
    marginBottom: Spacing.base,
  },
  closeWrap: {
    marginTop: Spacing.base,
    marginHorizontal: Spacing.base,
  },
  buildingList: {
    maxHeight: 400,
  },
  buildingItem: {
    paddingVertical: Spacing.md,
    paddingHorizontal: Spacing.lg,
    borderBottomWidth: StyleSheet.hairlineWidth,
    minHeight: 50,
    justifyContent: "center",
  },
  buildingItemText: {
    fontSize: FontSize.base,
  },
  buildingItemTextSelected: {
    fontWeight: FontWeight.semibold,
  },
});
