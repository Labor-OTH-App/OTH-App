import { SecondaryButton } from "@/components/ui/shared";
import {
  FontSize,
  FontWeight,
  Radius,
  Shadow,
  Spacing,
} from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { Ionicons } from "@expo/vector-icons";
import { Modal, Pressable, StyleSheet, Text, View } from "react-native";

export type LectureDetailAction = {
  label: string;
  onPress: () => void;
  destructive?: boolean;
};

type LectureDetailModalProps = {
  visible: boolean;
  title: string;
  time: string;
  location?: string;
  lecturers?: string;
  actions?: LectureDetailAction[];
  closeLabel: string;
  onClose: () => void;
};

export function LectureDetailModal({
  visible,
  title,
  time,
  location,
  lecturers,
  actions,
  closeLabel,
  onClose,
}: LectureDetailModalProps) {
  const { colors } = useAppTheme();

  return (
    <Modal
      transparent
      animationType="fade"
      visible={visible}
      onRequestClose={onClose}
    >
      <Pressable
        style={styles.backdrop}
        onPress={onClose}
        accessibilityRole="button"
      >
        <Pressable
          style={[styles.card, { backgroundColor: colors.cardBackground }]}
          onPress={() => {}}
        >
          <View style={styles.header}>
            <Text
              style={[styles.title, { color: colors.text }]}
              numberOfLines={2}
            >
              {title}
            </Text>
            <Pressable
              onPress={onClose}
              hitSlop={8}
              accessibilityRole="button"
              accessibilityLabel={closeLabel}
            >
              <Ionicons name="close" size={22} color={colors.text} />
            </Pressable>
          </View>
          <View style={styles.metaRow}>
            <Ionicons
              name="time-outline"
              size={18}
              color={colors.textSecondary}
            />
            <Text style={[styles.meta, { color: colors.text }]}>{time}</Text>
          </View>
          {!!location && (
            <View style={styles.metaRow}>
              <Ionicons
                name="location-outline"
                size={18}
                color={colors.textSecondary}
              />
              <Text style={[styles.meta, { color: colors.text }]}>
                {location}
              </Text>
            </View>
          )}
          {!!lecturers && (
            <View style={styles.metaRow}>
              <Ionicons
                name="person-outline"
                size={18}
                color={colors.textSecondary}
              />
              <Text style={[styles.meta, { color: colors.text }]}>
                {lecturers}
              </Text>
            </View>
          )}
          {!!actions?.length && (
            <View style={styles.actions}>
              {actions.map((action) =>
                action.destructive ? (
                  <Pressable
                    key={action.label}
                    onPress={() => {
                      onClose();
                      action.onPress();
                    }}
                    style={styles.dangerButton}
                  >
                    <Text style={[styles.dangerLabel, { color: colors.error }]}>
                      {action.label}
                    </Text>
                  </Pressable>
                ) : (
                  <SecondaryButton
                    key={action.label}
                    label={action.label}
                    onPress={() => {
                      onClose();
                      action.onPress();
                    }}
                    style={styles.stretch}
                  />
                ),
              )}
            </View>
          )}
        </Pressable>
      </Pressable>
    </Modal>
  );
}

const styles = StyleSheet.create({
  backdrop: {
    flex: 1,
    backgroundColor: "rgba(0,0,0,0.4)",
    justifyContent: "center",
    paddingHorizontal: Spacing.lg,
  },
  card: {
    borderRadius: Radius.lg,
    padding: Spacing.lg,
    gap: Spacing.sm,
    ...Shadow.elevated,
  },
  header: {
    flexDirection: "row",
    alignItems: "flex-start",
    gap: Spacing.sm,
  },
  title: {
    flex: 1,
    fontSize: FontSize.md,
    fontWeight: FontWeight.bold,
  },
  metaRow: {
    flexDirection: "row",
    alignItems: "center",
    gap: Spacing.sm,
  },
  meta: {
    flex: 1,
    fontSize: FontSize.sm,
  },
  actions: {
    gap: Spacing.sm,
    marginTop: Spacing.sm,
  },
  stretch: {
    alignSelf: "stretch",
  },
  dangerButton: {
    paddingVertical: Spacing.md,
    paddingHorizontal: Spacing.lg,
    alignItems: "center",
  },
  dangerLabel: {
    fontSize: FontSize.base,
    fontWeight: FontWeight.semibold,
  },
});
