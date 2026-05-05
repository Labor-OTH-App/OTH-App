import { useAppTheme } from "@/contexts/theme-context";
import React from "react";
import { useTranslation } from "react-i18next";
import {
  ActivityIndicator,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
} from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";

export interface CourseInfo {
  id: number;
  name: string;
  longName: string;
}

interface PersonalizedListEntry {
  id: string;
  name: string;
  baseClassName: string;
}

interface CourseSelectionProps {
  courses: CourseInfo[];
  starredIds: Set<number>;
  searchQuery: string;
  loading: boolean;
  onSearchChange: (query: string) => void;
  onSelectCourse: (course: CourseInfo) => void;
  onToggleStar: (courseId: number) => void;
  personalizedList?: PersonalizedListEntry[];
  onSelectPersonalized?: (id: string) => void;
  onRenamePersonalized?: (id: string) => void;
}

export function CourseSelection({
  courses,
  starredIds,
  searchQuery,
  loading,
  onSearchChange,
  onSelectCourse,
  onToggleStar,
  personalizedList,
  onSelectPersonalized,
  onRenamePersonalized,
}: CourseSelectionProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();

  const filteredCourses = courses.filter(
    (course) =>
      course.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      course.longName.toLowerCase().includes(searchQuery.toLowerCase()),
  );

  const starredCourses = filteredCourses
    .filter((course) => starredIds.has(course.id))
    .sort((a, b) => a.name.localeCompare(b.name));

  const otherCourses = filteredCourses
    .filter((course) => !starredIds.has(course.id))
    .sort((a, b) => a.name.localeCompare(b.name));

  const renderCourseItem = (course: CourseInfo, isStarred: boolean) => (
    <View key={course.id}>
      <View style={styles.courseItemRow}>
        <Pressable
          style={styles.courseItem}
          onPress={() => onSelectCourse(course)}
        >
          <Text style={styles.courseName}>{course.name}</Text>
          <Text style={styles.courseLongName}>{course.longName}</Text>
        </Pressable>
        <Pressable
          style={styles.starButton}
          onPress={() => onToggleStar(course.id)}
        >
          <Text style={styles.starIcon}>{isStarred ? "★" : "☆"}</Text>
        </Pressable>
      </View>
      <View style={styles.separator} />
    </View>
  );

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.content}>
        <Text style={styles.pageTitle}>{t("untis.courseSelection.title")}</Text>
        <TextInput
          style={styles.searchInput}
          placeholder={t("untis.courseSelection.search_placeholder")}
          value={searchQuery}
          onChangeText={onSearchChange}
          autoCapitalize="none"
          placeholderTextColor={colors.textSecondary}
        />
        {loading ? (
          <ActivityIndicator
            size="large"
            color={colors.primary}
            style={{ marginTop: 20 }}
          />
        ) : (
          <ScrollView>
            {!!personalizedList?.length && !!onSelectPersonalized && (
              <>
                <Text style={styles.sectionHeader}>
                  {t("untis.courseSelection.personalized")}
                </Text>
                {personalizedList.map((pc) => (
                  <View key={pc.id}>
                    <View style={styles.courseItemRow}>
                      <Pressable
                        style={styles.courseItem}
                        onPress={() => onSelectPersonalized(pc.id)}
                      >
                        <Text style={styles.courseName}>{`★ ${pc.name}`}</Text>
                        <Text style={styles.courseLongName}>
                          {pc.baseClassName}
                        </Text>
                      </Pressable>
                      {onRenamePersonalized && (
                        <Pressable
                          style={styles.starButton}
                          onPress={() => onRenamePersonalized(pc.id)}
                        >
                          <Text style={styles.renameIcon}>✎</Text>
                        </Pressable>
                      )}
                    </View>
                    <View style={styles.separator} />
                  </View>
                ))}
              </>
            )}

            {starredCourses.length > 0 && (
              <>
                <Text style={styles.sectionHeader}>
                  {t("untis.courseSelection.favorites")}
                </Text>
                {starredCourses.map((course) => renderCourseItem(course, true))}
              </>
            )}

            {otherCourses.length > 0 && (
              <>
                <Text style={styles.sectionHeader}>
                  {t("untis.courseSelection.all_courses")}
                </Text>
                {otherCourses.map((course) => renderCourseItem(course, false))}
              </>
            )}

            {starredCourses.length === 0 && otherCourses.length === 0 && (
              <Text style={styles.emptyText}>
                {t("untis.courseSelection.no_courses")}
              </Text>
            )}
          </ScrollView>
        )}
      </View>
    </SafeAreaView>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    content: {
      flex: 1,
      padding: 16,
    },
    pageTitle: {
      fontSize: 32,
      fontWeight: "bold",
      color: colors.text,
      marginBottom: 24,
    },
    searchInput: {
      height: 48,
      borderColor: colors.border,
      borderWidth: 1,
      marginBottom: 16,
      paddingHorizontal: 12,
      borderRadius: 8,
      color: colors.text,
      backgroundColor: colors.surface,
      fontSize: 16,
    },
    sectionHeader: {
      fontSize: 14,
      fontWeight: "600",
      color: colors.textSecondary,
      paddingVertical: 10,
      paddingHorizontal: 4,
      marginTop: 8,
      textTransform: "uppercase",
      letterSpacing: 0.5,
    },
    courseItemRow: {
      flexDirection: "row",
      alignItems: "center",
      backgroundColor: colors.cardBackground,
    },
    courseItem: {
      flex: 1,
      paddingVertical: 14,
      paddingLeft: 12,
    },
    courseName: {
      fontSize: 16,
      fontWeight: "600",
      color: colors.text,
    },
    courseLongName: {
      fontSize: 13,
      color: colors.textSecondary,
      marginTop: 2,
    },
    starButton: {
      paddingHorizontal: 16,
      paddingVertical: 14,
      justifyContent: "center",
      alignItems: "center",
    },
    starIcon: {
      fontSize: 28,
      color: colors.primary,
    },
    renameIcon: {
      fontSize: 22,
      color: colors.primary,
    },
    separator: {
      height: 1,
      backgroundColor: colors.border,
    },
    emptyText: {
      textAlign: "center",
      marginTop: 40,
      color: colors.textSecondary,
    },
  });
