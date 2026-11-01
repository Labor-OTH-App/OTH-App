import {
  PrimaryButton,
  RowItem,
  SecondaryButton,
  SettingsCard,
  TextField,
} from "@/components/ui/shared";
import {
  FontSize,
  FontWeight,
  Radius,
  Shadow,
  Spacing,
} from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { appDateLocale, formatTimeForDisplay } from "@/utils/untis-helpers";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import {
  KeyboardAvoidingView,
  Modal,
  Platform,
  Pressable,
  StyleSheet,
  Text,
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
          <TextField
            style={styles.field}
            value={value}
            onChangeText={setValue}
            placeholder={placeholder}
            autoFocus
          />
          <View style={styles.row}>
            <SecondaryButton
              label={t("untis.personalize.cancel")}
              onPress={onCancel}
            />
            <PrimaryButton
              label={submitLabel}
              onPress={() => onSubmit(value.trim())}
            />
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
  icon?: string;
  destructive?: boolean;
};

type ActionSheetModalProps = {
  visible: boolean;
  title?: string;
  actions: ActionSheetItem[];
  cancelLabel: string;
  onCancel: () => void;
};

// Action sheet laid out like a settings card so destructive rows match More.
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
      <View style={styles.sheetBackdrop}>
        <SettingsCard>
          {!!title && (
            <Text
              style={[styles.sheetTitle, { borderBottomColor: colors.border }]}
            >
              {title}
            </Text>
          )}
          {actions.map((action, index) => (
            <RowItem
              key={`${action.label}-${index}`}
              icon={action.icon}
              label={action.label}
              danger={action.destructive}
              hideChevron
              onPress={() => {
                onCancel();
                action.onPress();
              }}
            />
          ))}
          <RowItem
            icon="close-outline"
            label={cancelLabel}
            danger
            hideChevron
            hideDivider
            onPress={onCancel}
          />
        </SettingsCard>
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
  const { t, i18n } = useTranslation();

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
    formatTimeForDisplay(date.getHours(), date.getMinutes());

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
          <TextField
            style={styles.field}
            value={title}
            onChangeText={setTitle}
            placeholder={t("untis.personalize.add_subject_placeholder")}
            autoFocus
          />
          <TextField
            style={styles.field}
            value={location}
            onChangeText={setLocation}
            placeholder={t("untis.personalize.add_location_placeholder")}
          />
          <View style={styles.dayRow}>
            {DAY_KEYS.map((key, i) => {
              const idx = i + 1;
              const active = day === idx;
              return (
                <Pressable
                  key={key}
                  style={[
                    styles.dayButton,
                    {
                      borderColor: colors.border,
                      backgroundColor: colors.surface,
                    },
                    active && {
                      backgroundColor: colors.primary,
                      borderColor: colors.primary,
                    },
                  ]}
                  onPress={() => setDay(idx)}
                >
                  <Text
                    style={[
                      styles.dayButtonText,
                      { color: active ? "#fff" : colors.text },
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
              style={[
                styles.timeButton,
                {
                  borderColor: colors.border,
                  backgroundColor: colors.surface,
                },
              ]}
              onPress={() => setPickerTarget("start")}
            >
              <Text style={[styles.timeButtonText, { color: colors.text }]}>
                {start}
              </Text>
            </Pressable>
            <Text style={[styles.timeSeparator, { color: colors.text }]}>
              –
            </Text>
            <Pressable
              style={[
                styles.timeButton,
                {
                  borderColor: colors.border,
                  backgroundColor: colors.surface,
                },
              ]}
              onPress={() => setPickerTarget("end")}
            >
              <Text style={[styles.timeButtonText, { color: colors.text }]}>
                {end}
              </Text>
            </Pressable>
          </View>
          <DateTimePickerModal
            isVisible={pickerTarget !== null}
            mode="time"
            locale={appDateLocale(i18n.language)}
            confirmTextIOS={t("untis.picker.confirm")}
            cancelTextIOS={t("untis.picker.cancel")}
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
            <Text style={[styles.recurrenceText, { color: colors.text }]}>
              {t("untis.personalize.repeat_every")}
            </Text>
            <TextField
              style={styles.recurrenceInput}
              keyboardType="number-pad"
              value={intervalText}
              onChangeText={setIntervalText}
              placeholder={t("untis.personalize.add_interval_placeholder")}
            />
            <Text style={[styles.recurrenceText, { color: colors.text }]}>
              {t("untis.personalize.weeks_suffix")}
            </Text>
          </View>
          {!!error && (
            <Text style={[styles.error, { color: colors.error }]}>{error}</Text>
          )}
          <View style={styles.row}>
            <SecondaryButton
              label={t("untis.personalize.cancel")}
              onPress={onCancel}
            />
            <PrimaryButton
              label={t("untis.personalize.add_submit")}
              onPress={submit}
            />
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
      paddingHorizontal: Spacing.lg,
    },
    sheetBackdrop: {
      flex: 1,
      backgroundColor: "rgba(0,0,0,0.4)",
      justifyContent: "center",
    },
    card: {
      backgroundColor: colors.cardBackground,
      borderRadius: Radius.lg,
      padding: Spacing.lg,
      ...Shadow.elevated,
    },
    title: {
      fontSize: FontSize.md,
      fontWeight: FontWeight.bold,
      color: colors.text,
      marginBottom: Spacing.sm,
    },
    message: {
      fontSize: FontSize.sm,
      color: colors.textSecondary,
      marginBottom: Spacing.md,
    },
    field: {
      marginBottom: Spacing.md,
    },
    sheetTitle: {
      fontSize: FontSize.md,
      fontWeight: FontWeight.bold,
      color: colors.text,
      paddingHorizontal: Spacing.base,
      paddingTop: Spacing.base,
      paddingBottom: Spacing.md,
      borderBottomWidth: StyleSheet.hairlineWidth,
    },
    row: {
      flexDirection: "row",
      justifyContent: "flex-end",
      gap: Spacing.sm,
      marginTop: Spacing.xs,
    },
    dayRow: {
      flexDirection: "row",
      gap: Spacing.xs,
      marginBottom: Spacing.md,
    },
    dayButton: {
      flex: 1,
      paddingVertical: Spacing.sm,
      borderRadius: Radius.sm,
      borderWidth: StyleSheet.hairlineWidth,
      alignItems: "center",
    },
    dayButtonText: {
      fontSize: FontSize.sm,
      fontWeight: FontWeight.semibold,
    },
    timeRow: {
      flexDirection: "row",
      alignItems: "center",
      gap: Spacing.sm,
      marginBottom: Spacing.md,
    },
    timeButton: {
      flex: 1,
      height: 48,
      borderWidth: StyleSheet.hairlineWidth,
      borderRadius: Radius.md,
      justifyContent: "center",
      paddingHorizontal: Spacing.md,
    },
    timeButtonText: {
      fontSize: FontSize.base,
    },
    timeSeparator: {
      fontSize: FontSize.base,
    },
    error: {
      fontSize: FontSize.sm,
      marginBottom: Spacing.sm,
    },
    recurrenceInlineRow: {
      flexDirection: "row",
      alignItems: "center",
      gap: Spacing.sm,
      marginBottom: Spacing.sm,
    },
    recurrenceText: {
      fontSize: FontSize.base,
    },
    recurrenceInput: {
      width: Spacing.xxl * 2,
      textAlign: "center",
      paddingHorizontal: Spacing.sm,
    },
  });
