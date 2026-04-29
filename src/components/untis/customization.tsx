import { useAppTheme } from "@/contexts/theme-context";
import { CustomCourse, Customization } from "@/utils/untis-storage";
import React, { useState } from "react";
import { useTranslation } from "react-i18next";
import {
  Alert,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
} from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";

// A subject currently present in the user's timetable (used to build the hide/rename list).
export interface SubjectEntry {
  id: number;
  name: string;
  displayName: string;
}

interface CustomizationScreenProps {
  customization: Customization;
  subjects: SubjectEntry[];
  onChange: (next: Customization) => void;
  onReset: () => void;
  onClose: () => void;
}

// Generates a simple unique id for a custom course (no external uuid dep).
function makeId(): string {
  return `cc-${Date.now()}-${Math.floor(Math.random() * 10000)}`;
}

// Valid "HH:MM" check used before saving a custom course.
function isValidTime(t: string): boolean {
  return /^([01]\d|2[0-3]):[0-5]\d$/.test(t.trim());
}

// Valid day-of-week check (1..7).
function isValidDay(n: number): boolean {
  return Number.isInteger(n) && n >= 1 && n <= 7;
}

// Short day label (Mon..Sun) for the custom-courses list.
function dayLabel(day: number, t: (key: string) => string): string {
  const keys = [
    "untis.customize.days.mon",
    "untis.customize.days.tue",
    "untis.customize.days.wed",
    "untis.customize.days.thu",
    "untis.customize.days.fri",
    "untis.customize.days.sat",
    "untis.customize.days.sun",
  ];
  return t(keys[day - 1] ?? keys[0]);
}

export function CustomizationScreen({
  customization,
  subjects,
  onChange,
  onReset,
  onClose,
}: CustomizationScreenProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();

  // Local copy of the calendar name (saved on blur or via the save button).
  const [nameDraft, setNameDraft] = useState(customization.customName ?? "");

  // Local state for the "add custom course" form.
  const [newTitle, setNewTitle] = useState("");
  const [newDay, setNewDay] = useState("1");
  const [newStart, setNewStart] = useState("08:00");
  const [newEnd, setNewEnd] = useState("09:30");
  const [newLocation, setNewLocation] = useState("");

  // Persists the calendar-name draft.
  const handleSaveName = () => {
    const trimmed = nameDraft.trim();
    onChange({ ...customization, customName: trimmed === "" ? null : trimmed });
  };

  // Toggles a subject between hidden and visible.
  const toggleHide = (subjectId: number) => {
    const hidden = new Set(customization.hiddenSubjectIds);
    if (hidden.has(subjectId)) hidden.delete(subjectId);
    else hidden.add(subjectId);
    onChange({ ...customization, hiddenSubjectIds: [...hidden] });
  };

  // Prompts the user to rename a subject via a simple alert flow.
  const renameSubject = (subjectId: number, currentName: string) => {
    Alert.prompt?.(
      t("untis.customize.rename_prompt_title"),
      t("untis.customize.rename_prompt_message"),
      (text?: string) => {
        const trimmed = (text ?? "").trim();
        const renamed = { ...customization.renamedSubjects };
        if (trimmed === "") {
          delete renamed[subjectId];
        } else {
          renamed[subjectId] = trimmed;
        }
        onChange({ ...customization, renamedSubjects: renamed });
      },
      "plain-text",
      currentName,
    );
  };

  // Adds a new custom course after validating the form inputs.
  const addCustomCourse = () => {
    if (newTitle.trim() === "") {
      Alert.alert(
        t("untis.customize.invalid_title_title"),
        t("untis.customize.invalid_title_message"),
      );
      return;
    }
    const dayNum = parseInt(newDay, 10);
    if (!isValidDay(dayNum)) {
      Alert.alert(
        t("untis.customize.invalid_day_title"),
        t("untis.customize.invalid_day_message"),
      );
      return;
    }
    if (!isValidTime(newStart) || !isValidTime(newEnd)) {
      Alert.alert(
        t("untis.customize.invalid_time_title"),
        t("untis.customize.invalid_time_message"),
      );
      return;
    }
    const course: CustomCourse = {
      id: makeId(),
      title: newTitle.trim(),
      location: newLocation.trim() || undefined,
      dayOfWeek: dayNum,
      startTime: newStart.trim(),
      endTime: newEnd.trim(),
    };
    onChange({
      ...customization,
      customCourses: [...customization.customCourses, course],
    });
    setNewTitle("");
    setNewDay("1");
    setNewStart("08:00");
    setNewEnd("09:30");
    setNewLocation("");
  };

  // Removes a previously added custom course.
  const removeCustomCourse = (id: string) => {
    onChange({
      ...customization,
      customCourses: customization.customCourses.filter((c) => c.id !== id),
    });
  };

  // Asks for confirmation, then wipes all customizations.
  const handleReset = () => {
    Alert.alert(
      t("untis.customize.reset_title"),
      t("untis.customize.reset_message"),
      [
        { text: t("untis.customize.cancel"), style: "cancel" },
        {
          text: t("untis.customize.reset"),
          style: "destructive",
          onPress: () => {
            setNameDraft("");
            onReset();
          },
        },
      ],
    );
  };

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.header}>
        <Pressable onPress={onClose} style={styles.closeButton}>
          <Text style={styles.closeButtonText}>{t("untis.customize.back")}</Text>
        </Pressable>
        <Text style={styles.pageTitle}>{t("untis.customize.title")}</Text>
        <View style={styles.closeButton} />
      </View>

      <ScrollView contentContainerStyle={styles.content}>
        {/* Section 1: calendar name */}
        <Text style={styles.sectionHeader}>
          {t("untis.customize.calendar_name")}
        </Text>
        <TextInput
          style={styles.input}
          value={nameDraft}
          onChangeText={setNameDraft}
          onBlur={handleSaveName}
          placeholder={t("untis.customize.calendar_name_placeholder")}
          placeholderTextColor={colors.textSecondary}
        />
        <Pressable style={styles.primaryButton} onPress={handleSaveName}>
          <Text style={styles.primaryButtonText}>
            {t("untis.customize.save_name")}
          </Text>
        </Pressable>

        {/* Section 2: subjects currently in the timetable */}
        <Text style={styles.sectionHeader}>
          {t("untis.customize.subjects")}
        </Text>
        {subjects.length === 0 && (
          <Text style={styles.emptyText}>
            {t("untis.customize.no_subjects")}
          </Text>
        )}
        {subjects.map((s) => {
          const hidden = customization.hiddenSubjectIds.includes(s.id);
          const renamed = customization.renamedSubjects[s.id];
          return (
            <View key={s.id} style={styles.row}>
              <View style={styles.rowInfo}>
                <Text style={styles.rowTitle}>{renamed ?? s.displayName}</Text>
                {renamed && (
                  <Text style={styles.rowSubtitle}>
                    {t("untis.customize.original_name", { name: s.name })}
                  </Text>
                )}
              </View>
              <Pressable
                style={styles.smallButton}
                onPress={() => renameSubject(s.id, renamed ?? s.displayName)}
              >
                <Text style={styles.smallButtonText}>
                  {t("untis.customize.rename")}
                </Text>
              </Pressable>
              <Pressable
                style={[styles.smallButton, hidden && styles.smallButtonActive]}
                onPress={() => toggleHide(s.id)}
              >
                <Text style={styles.smallButtonText}>
                  {hidden
                    ? t("untis.customize.show")
                    : t("untis.customize.hide")}
                </Text>
              </Pressable>
            </View>
          );
        })}

        {/* Section 3: custom courses list */}
        <Text style={styles.sectionHeader}>
          {t("untis.customize.custom_courses")}
        </Text>
        {customization.customCourses.length === 0 && (
          <Text style={styles.emptyText}>
            {t("untis.customize.no_custom_courses")}
          </Text>
        )}
        {customization.customCourses.map((c) => (
          <View key={c.id} style={styles.row}>
            <View style={styles.rowInfo}>
              <Text style={styles.rowTitle}>{c.title}</Text>
              <Text style={styles.rowSubtitle}>
                {dayLabel(c.dayOfWeek, t)} {c.startTime}–{c.endTime}
                {c.location ? ` · ${c.location}` : ""}
              </Text>
            </View>
            <Pressable
              style={styles.smallButton}
              onPress={() => removeCustomCourse(c.id)}
            >
              <Text style={styles.smallButtonText}>
                {t("untis.customize.remove")}
              </Text>
            </Pressable>
          </View>
        ))}

        {/* Section 3b: add a new custom course */}
        <View style={styles.formCard}>
          <Text style={styles.formLabel}>
            {t("untis.customize.add_course")}
          </Text>
          <TextInput
            style={styles.input}
            value={newTitle}
            onChangeText={setNewTitle}
            placeholder={t("untis.customize.form.title")}
            placeholderTextColor={colors.textSecondary}
          />
          <TextInput
            style={styles.input}
            value={newDay}
            onChangeText={setNewDay}
            keyboardType="number-pad"
            placeholder={t("untis.customize.form.day")}
            placeholderTextColor={colors.textSecondary}
          />
          <View style={styles.timeRow}>
            <TextInput
              style={[styles.input, styles.timeInput]}
              value={newStart}
              onChangeText={setNewStart}
              placeholder={t("untis.customize.form.start")}
              placeholderTextColor={colors.textSecondary}
            />
            <TextInput
              style={[styles.input, styles.timeInput]}
              value={newEnd}
              onChangeText={setNewEnd}
              placeholder={t("untis.customize.form.end")}
              placeholderTextColor={colors.textSecondary}
            />
          </View>
          <TextInput
            style={styles.input}
            value={newLocation}
            onChangeText={setNewLocation}
            placeholder={t("untis.customize.form.location")}
            placeholderTextColor={colors.textSecondary}
          />
          <Pressable style={styles.primaryButton} onPress={addCustomCourse}>
            <Text style={styles.primaryButtonText}>
              {t("untis.customize.add")}
            </Text>
          </Pressable>
        </View>

        {/* Section 4: reset */}
        <Pressable style={styles.dangerButton} onPress={handleReset}>
          <Text style={styles.dangerButtonText}>
            {t("untis.customize.reset")}
          </Text>
        </Pressable>
      </ScrollView>
    </SafeAreaView>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    header: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      paddingHorizontal: 12,
      paddingVertical: 10,
      backgroundColor: colors.surface,
    },
    closeButton: {
      minWidth: 60,
      paddingVertical: 6,
    },
    closeButtonText: {
      color: colors.primary,
      fontSize: 16,
      fontWeight: "600",
    },
    pageTitle: {
      fontSize: 18,
      fontWeight: "700",
      color: colors.text,
      flex: 1,
      textAlign: "center",
    },
    content: {
      padding: 16,
      paddingBottom: 48,
    },
    sectionHeader: {
      fontSize: 14,
      fontWeight: "600",
      color: colors.textSecondary,
      marginTop: 18,
      marginBottom: 8,
      textTransform: "uppercase",
      letterSpacing: 0.5,
    },
    input: {
      height: 44,
      borderColor: colors.border,
      borderWidth: 1,
      marginBottom: 10,
      paddingHorizontal: 12,
      borderRadius: 8,
      color: colors.text,
      backgroundColor: colors.surface,
      fontSize: 15,
    },
    primaryButton: {
      backgroundColor: colors.primary,
      paddingVertical: 12,
      borderRadius: 8,
      alignItems: "center",
      marginBottom: 4,
    },
    primaryButtonText: {
      color: "#fff",
      fontWeight: "600",
      fontSize: 15,
    },
    row: {
      flexDirection: "row",
      alignItems: "center",
      backgroundColor: colors.cardBackground,
      borderRadius: 8,
      padding: 10,
      marginBottom: 8,
      gap: 8,
    },
    rowInfo: {
      flex: 1,
    },
    rowTitle: {
      fontSize: 15,
      fontWeight: "600",
      color: colors.text,
    },
    rowSubtitle: {
      fontSize: 12,
      color: colors.textSecondary,
      marginTop: 2,
    },
    smallButton: {
      paddingHorizontal: 10,
      paddingVertical: 6,
      borderRadius: 6,
      backgroundColor: colors.surface,
      borderWidth: 1,
      borderColor: colors.border,
    },
    smallButtonActive: {
      backgroundColor: colors.primary,
      borderColor: colors.primary,
    },
    smallButtonText: {
      color: colors.text,
      fontSize: 13,
      fontWeight: "600",
    },
    emptyText: {
      color: colors.textSecondary,
      fontStyle: "italic",
      marginBottom: 8,
    },
    formCard: {
      backgroundColor: colors.cardBackground,
      borderRadius: 8,
      padding: 12,
      marginTop: 6,
      marginBottom: 16,
    },
    formLabel: {
      fontSize: 14,
      fontWeight: "600",
      color: colors.text,
      marginBottom: 10,
    },
    timeRow: {
      flexDirection: "row",
      gap: 8,
    },
    timeInput: {
      flex: 1,
    },
    dangerButton: {
      backgroundColor: "#E57373",
      paddingVertical: 12,
      borderRadius: 8,
      alignItems: "center",
      marginTop: 8,
    },
    dangerButtonText: {
      color: "#fff",
      fontWeight: "700",
      fontSize: 15,
    },
  });
