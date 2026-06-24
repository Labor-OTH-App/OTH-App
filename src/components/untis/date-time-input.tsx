import type { ThemeColors } from "@/contexts/theme-context";
import { useAppTheme } from "@/contexts/theme-context";
import {
  formatDateForDisplay,
  formatTimeForDisplay,
} from "@/utils/untis-helpers";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { Pressable, Text, StyleSheet } from "react-native";
import DateTimePickerModal, {
  type ReactNativeModalDateTimePickerProps,
} from "react-native-modal-datetime-picker";

export type DateTimeInputProps = {
  title: string;
} & Omit<ReactNativeModalDateTimePickerProps, "isVisible" | "onCancel">;
export function DateTimeInput({
  title,
  mode,
  date,
  onConfirm,
  ...rest
}: DateTimeInputProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);

  const [open, setIsOpen] = useState(false);

  return (
    <>
      <Text style={styles.label}>{title}</Text>
      <Pressable style={styles.pickerButton} onPress={() => setIsOpen(true)}>
        {date && <DateDisplay date={date} mode={mode} />}
      </Pressable>
      <DateTimePickerModal
        {...{ mode, date, ...rest }}
        isVisible={open}
        onConfirm={(date) => {
          setIsOpen(false);
          onConfirm(date);
        }}
        onCancel={() => setIsOpen(false)}
      />
    </>
  );
}

function DateDisplay({
  date,
  mode,
}: {
  date: Date;
  mode: ReactNativeModalDateTimePickerProps["mode"];
}) {
  const { colors } = useAppTheme();
  const { pickerButtonText } = createStyles(colors);
  const {
    i18n: { language },
  } = useTranslation();
  const dateLocale = language === "de" ? "de-DE" : "en-US";

  return (
    <Text style={pickerButtonText}>
      {mode === "date"
        ? formatDateForDisplay(date, dateLocale)
        : formatTimeForDisplay(date.getHours(), date.getMinutes())}
    </Text>
  );
}

function createStyles(colors: ThemeColors) {
  return StyleSheet.create({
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
  });
}
