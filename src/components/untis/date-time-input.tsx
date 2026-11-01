import { RowItem } from "@/components/ui/shared";
import {
  appDateLocale,
  formatDateForDisplay,
  formatTimeForDisplay,
} from "@/utils/untis-helpers";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import DateTimePickerModal, {
  type ReactNativeModalDateTimePickerProps,
} from "react-native-modal-datetime-picker";

export type DateTimeInputProps = {
  title: string;
  hideDivider?: boolean;
} & Omit<ReactNativeModalDateTimePickerProps, "isVisible" | "onCancel">;

export function DateTimeInput({
  title,
  mode,
  date,
  onConfirm,
  hideDivider,
  ...rest
}: DateTimeInputProps) {
  const [open, setIsOpen] = useState(false);
  const { t, i18n } = useTranslation();
  const dateLocale = appDateLocale(i18n.language);
  const value =
    date instanceof Date
      ? mode === "date"
        ? formatDateForDisplay(date, dateLocale)
        : formatTimeForDisplay(date.getHours(), date.getMinutes())
      : "";

  return (
    <>
      <RowItem
        label={title}
        value={value}
        hideDivider={hideDivider}
        onPress={() => setIsOpen(true)}
      />
      <DateTimePickerModal
        {...{ mode, date, ...rest }}
        locale={dateLocale}
        confirmTextIOS={t("untis.picker.confirm")}
        cancelTextIOS={t("untis.picker.cancel")}
        isVisible={open}
        onConfirm={(selected) => {
          setIsOpen(false);
          onConfirm(selected);
        }}
        onCancel={() => setIsOpen(false)}
      />
    </>
  );
}
