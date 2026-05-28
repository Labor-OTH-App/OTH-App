import { useAppTheme } from "@/contexts/theme-context";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import {
    KeyboardAvoidingView,
    Modal,
    Platform,
    Pressable,
    StyleSheet,
    Text,
    TextInput,
    View,
} from "react-native";
import DateTimePickerModal from "react-native-modal-datetime-picker";

// Props shared by the simple text-prompt modals (name PC, rename subject).
type TextPromptProps = {
  visible: boolean;
  title: string;
  message?: string;
  initialValue?: string;
  placeholder?: string;
  submitLabel: string;
  onSubmit: (value: string) => void;
  onCancel: () => void;
};

// Generic single-input prompt — replaces Alert.prompt so Android works too.
export function TextPromptModal({
  visible,
  title,
  message,
  initialValue,
  placeholder,
  submitLabel,
  onSubmit,
  onCancel,
}: TextPromptProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();
  const [value, setValue] = useState(initialValue ?? "");
  const [prevVisible, setPrevVisible] = useState(visible);

  if (visible !== prevVisible) {
    setPrevVisible(visible);
    if (visible) {
      setValue(initialValue ?? "");
    }
  }

  return (
    <Modal
      transparent
      animationType="fade"
      visible={visible}
      onRequestClose={onCancel}
    >
      <KeyboardAvoidingView
        behavior={Platform.OS === "ios" ? "padding" : undefined}
        style={styles.backdrop}
      >
        <View style={styles.card}>
          <Text style={styles.title}>{title}</Text>
          {!!message && <Text style={styles.message}>{message}</Text>}
          <TextInput
            style={styles.input}
            value={value}
            onChangeText={setValue}
            placeholder={placeholder}
            placeholderTextColor={colors.textSecondary}
            autoFocus
          />
          <View style={styles.row}>
            <Pressable style={styles.secondaryButton} onPress={onCancel}>
              <Text style={styles.secondaryButtonText}>
                {t("untis.personalize.cancel")}
              </Text>
            </Pressable>
            <Pressable
              style={styles.primaryButton}
              onPress={() => onSubmit(value.trim())}
            >
              <Text style={styles.primaryButtonText}>{submitLabel}</Text>
            </Pressable>
          </View>
        </View>
      </KeyboardAvoidingView>
    </Modal>
  );
}

// One option in the More menu (e.g., Rename, Reset, Delete).
export type ActionSheetItem = {
  label: string;
  onPress: () => void;
  destructive?: boolean;
};

type ActionSheetModalProps = {
  visible: boolean;
  title?: string;
  actions: ActionSheetItem[];
  cancelLabel: string;
  onCancel: () => void;
};

// Custom action-sheet modal — styled like the other prompt modals (centered
// card with rounded pill buttons), avoids Android's 3-button Alert.alert limit.
export function ActionSheetModal({
  visible,
  title,
  actions,
  cancelLabel,
  onCancel,
}: ActionSheetModalProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  return (
    <Modal
      transparent
      animationType="fade"
      visible={visible}
      onRequestClose={onCancel}
    >
      <View style={styles.backdrop}>
        <View style={styles.card}>
          {!!title && <Text style={styles.title}>{title}</Text>}
          <View style={styles.actionStack}>
            {actions.map((a, i) => (
              <Pressable
                key={`${a.label}-${i}`}
                style={
                  a.destructive ? styles.dangerButton : styles.primaryButton
                }
                onPress={() => {
                  onCancel();
                  a.onPress();
                }}
              >
                <Text style={styles.primaryButtonText}>{a.label}</Text>
              </Pressable>
            ))}
            <Pressable style={styles.secondaryButton} onPress={onCancel}>
              <Text style={styles.secondaryButtonText}>{cancelLabel}</Text>
            </Pressable>
          </View>
        </View>
      </View>
    </Modal>
  );
}

// Submitted payload for the "Add subject" modal.
export type AddSubjectPayload = {
  title: string;
  location?: string;
  dayOfWeek: number;
  startTime: string;
  endTime: string;
  weekInterval: number; // 1 = weekly, 2 = biweekly, 3 = every 3 weeks
};

const DAY_KEYS = ["mon", "tue", "wed", "thu", "fri", "sat", "sun"] as const;

type AddSubjectProps = {
  visible: boolean;
  initialDay: number;
  initialStart: string;
  initialEnd: string;
  onSubmit: (payload: AddSubjectPayload) => void;
  onCancel: () => void;
};

// Small form used when the user taps an empty slot — day/time are pre-filled.
export function AddSubjectModal({
  visible,
  initialDay,
  initialStart,
  initialEnd,
  onSubmit,
  onCancel,
}: AddSubjectProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();

  const [title, setTitle] = useState("");
  const [location, setLocation] = useState("");
  const [day, setDay] = useState(initialDay);
  const [start, setStart] = useState(initialStart);
  const [end, setEnd] = useState(initialEnd);
  const [intervalText, setIntervalText] = useState("1");
  const [error, setError] = useState<string | null>(null);
  const [pickerTarget, setPickerTarget] = useState<"start" | "end" | null>(
    null,
  );
  const [prevVisible, setPrevVisible] = useState(visible);

  if (visible !== prevVisible) {
    setPrevVisible(visible);
    if (visible) {
      setTitle("");
      setLocation("");
      setDay(initialDay);
      setStart(initialStart);
      setEnd(initialEnd);
      setIntervalText("1");
      setError(null);
      setPickerTarget(null);
    }
  }

  // Formats a Date to "HH:MM" for display and storage.
  const toTimeString = (date: Date): string =>
    date.toLocaleTimeString([], {
      hour: "2-digit",
      minute: "2-digit",
      hour12: false,
    });

  // Parses a "HH:MM" string into a Date (today's date, time set accordingly).
  const parseTimeString = (s: string): Date => {
    const [h, m] = s.split(":").map(Number);
    const d = new Date();
    d.setHours(h ?? 0, m ?? 0, 0, 0);
    return d;
  };

  // Validates the form, then forwards a clean payload to the parent.
  const submit = () => {
    if (!title.trim()) {
      setError(t("untis.personalize.error_title_required"));
      return;
    }
    const parsedInterval = parseInt(intervalText, 10);
    const weekInterval =
      Number.isFinite(parsedInterval) && parsedInterval > 0
        ? parsedInterval
        : 1;
    onSubmit({
      title: title.trim(),
      location: location.trim() || undefined,
      dayOfWeek: day,
      startTime: start.trim(),
      endTime: end.trim(),
      weekInterval,
    });
  };

  return (
    <Modal
      transparent
      animationType="fade"
      visible={visible}
      onRequestClose={onCancel}
    >
      <KeyboardAvoidingView
        behavior={Platform.OS === "ios" ? "padding" : undefined}
        style={styles.backdrop}
      >
        <View style={styles.card}>
          <Text style={styles.title}>{t("untis.personalize.add_title")}</Text>
          <TextInput
            style={styles.input}
            value={title}
            onChangeText={setTitle}
            placeholder={t("untis.personalize.add_subject_placeholder")}
            placeholderTextColor={colors.textSecondary}
            autoFocus
          />
          <TextInput
            style={styles.input}
            value={location}
            onChangeText={setLocation}
            placeholder={t("untis.personalize.add_location_placeholder")}
            placeholderTextColor={colors.textSecondary}
          />
          <View style={styles.dayRow}>
            {DAY_KEYS.map((key, i) => {
              const idx = i + 1;
              const active = day === idx;
              return (
                <Pressable
                  key={key}
                  style={[styles.dayButton, active && styles.dayButtonActive]}
                  onPress={() => setDay(idx)}
                >
                  <Text
                    style={[
                      styles.dayButtonText,
                      active && styles.dayButtonTextActive,
                    ]}
                  >
                    {t(`untis.personalize.days.${key}`)}
                  </Text>
                </Pressable>
              );
            })}
          </View>
          <View style={styles.timeRow}>
            <Pressable
              style={[styles.input, styles.timeInput, styles.timeButton]}
              onPress={() => setPickerTarget("start")}
            >
              <Text style={styles.timeButtonText}>{start}</Text>
            </Pressable>
            <Text style={styles.timeSeparator}>–</Text>
            <Pressable
              style={[styles.input, styles.timeInput, styles.timeButton]}
              onPress={() => setPickerTarget("end")}
            >
              <Text style={styles.timeButtonText}>{end}</Text>
            </Pressable>
          </View>
          <DateTimePickerModal
            isVisible={pickerTarget !== null}
            mode="time"
            date={parseTimeString(pickerTarget === "end" ? end : start)}
            is24Hour
            onConfirm={(date) => {
              const value = toTimeString(date);
              if (pickerTarget === "start") {
                setStart(value);
              } else {
                setEnd(value);
              }
              setPickerTarget(null);
            }}
            onCancel={() => setPickerTarget(null)}
          />
          <View style={styles.recurrenceInlineRow}>
            <Text style={styles.recurrenceText}>
              {t("untis.personalize.repeat_every")}
            </Text>
            <TextInput
              style={styles.recurrenceInput}
              keyboardType="number-pad"
              value={intervalText}
              onChangeText={setIntervalText}
              placeholder={t("untis.personalize.add_interval_placeholder")}
              placeholderTextColor={colors.textSecondary}
            />
            <Text style={styles.recurrenceText}>
              {t("untis.personalize.weeks_suffix")}
            </Text>
          </View>
          {!!error && <Text style={styles.error}>{error}</Text>}
          <View style={styles.row}>
            <Pressable style={styles.secondaryButton} onPress={onCancel}>
              <Text style={styles.secondaryButtonText}>
                {t("untis.personalize.cancel")}
              </Text>
            </Pressable>
            <Pressable style={styles.primaryButton} onPress={submit}>
              <Text style={styles.primaryButtonText}>
                {t("untis.personalize.add_submit")}
              </Text>
            </Pressable>
          </View>
        </View>
      </KeyboardAvoidingView>
    </Modal>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    backdrop: {
      flex: 1,
      backgroundColor: "rgba(0,0,0,0.4)",
      justifyContent: "center",
      paddingHorizontal: 20,
    },
    card: {
      backgroundColor: colors.surface,
      borderRadius: 12,
      padding: 18,
    },
    title: {
      fontSize: 17,
      fontWeight: "700",
      color: colors.text,
      marginBottom: 8,
    },
    message: {
      fontSize: 14,
      color: colors.textSecondary,
      marginBottom: 12,
    },
    input: {
      height: 44,
      borderColor: colors.border,
      borderWidth: 1,
      borderRadius: 8,
      paddingHorizontal: 12,
      color: colors.text,
      backgroundColor: colors.background,
      fontSize: 15,
      marginBottom: 10,
    },
    row: {
      flexDirection: "row",
      justifyContent: "flex-end",
      gap: 10,
      marginTop: 6,
    },
    primaryButton: {
      backgroundColor: colors.primary,
      paddingHorizontal: 16,
      paddingVertical: 10,
      borderRadius: 8,
      alignItems: "center",
    },
    primaryButtonText: {
      color: "#fff",
      fontWeight: "600",
      fontSize: 15,
    },
    secondaryButton: {
      paddingHorizontal: 16,
      paddingVertical: 10,
      borderRadius: 8,
      borderWidth: 1,
      borderColor: colors.border,
      backgroundColor: colors.background,
      alignItems: "center",
    },
    secondaryButtonText: {
      color: colors.text,
      fontWeight: "600",
      fontSize: 15,
    },
    dayRow: {
      flexDirection: "row",
      gap: 4,
      marginBottom: 10,
    },
    dayButton: {
      flex: 1,
      paddingVertical: 8,
      borderRadius: 6,
      borderWidth: 1,
      borderColor: colors.border,
      backgroundColor: colors.background,
      alignItems: "center",
    },
    dayButtonActive: {
      backgroundColor: colors.primary,
      borderColor: colors.primary,
    },
    dayButtonText: {
      color: colors.text,
      fontSize: 13,
      fontWeight: "600",
    },
    dayButtonTextActive: {
      color: "#fff",
    },
    timeRow: {
      flexDirection: "row",
      alignItems: "center",
      gap: 8,
    },
    timeInput: {
      flex: 1,
    },
    timeButton: {
      justifyContent: "center",
      marginBottom: 10,
    },
    timeButtonText: {
      color: colors.text,
      fontSize: 15,
    },
    timeSeparator: {
      color: colors.text,
      fontSize: 16,
      marginBottom: 10,
    },
    error: {
      color: "#E57373",
      fontSize: 13,
      marginBottom: 6,
    },
    recurrenceInlineRow: {
      flexDirection: "row",
      alignItems: "center",
      gap: 8,
      marginTop: 2,
      marginBottom: 8,
    },
    recurrenceText: {
      color: colors.text,
      fontSize: 15,
    },
    recurrenceInput: {
      minWidth: 56,
      height: 40,
      borderColor: colors.border,
      borderWidth: 1,
      borderRadius: 8,
      paddingHorizontal: 10,
      color: colors.text,
      backgroundColor: colors.background,
      fontSize: 15,
      textAlign: "center",
    },
    actionStack: {
      gap: 10,
      marginTop: 4,
    },
    dangerButton: {
      backgroundColor: "#E57373",
      paddingHorizontal: 16,
      paddingVertical: 12,
      borderRadius: 8,
      alignItems: "center",
    },
  });
