import { useAppTheme } from "@/contexts/theme-context";
import { applyCourseQuery } from "@/utils/untis-courses";
import React, { useDeferredValue, useState } from "react";
import { useTranslation } from "react-i18next";
import {
  ActivityIndicator,
  Pressable,
  SectionList,
  StyleSheet,
  Text,
  TextInput,
  View,
} from "react-native";

export type CourseInfo = {
  id: number;
  name: string;
  longName: string;
};

type PersonalizedListEntry = {
  id: string;
  name: string;
  baseClassName: string;
};

type CourseSelectionProps = {
  courses: CourseInfo[];
  starredIds: Set<number>;
  loading: boolean;
  searchQuery?: string;
  onSearchChange?: (query: string) => void;
  onSelectCourse: (course: CourseInfo) => void;
  onToggleStar: (courseId: number) => void;
  personalizedList?: PersonalizedListEntry[];
  onSelectPersonalized?: (id: string) => void;
};

type SearchResultItem =
  | {
      key: string;
      type: "course";
      course: CourseInfo;
      isStarred: boolean;
    }
  | {
      key: string;
      type: "personalized";
      personalized: PersonalizedListEntry;
    };

type SearchResultSection = {
  title: string;
  data: SearchResultItem[];
};

export function CourseSelection({
  courses,
  starredIds,
  loading,
  searchQuery,
  onSearchChange,
  onSelectCourse,
  onToggleStar,
  personalizedList,
  onSelectPersonalized,
}: CourseSelectionProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const [internalSearchQuery, setInternalSearchQuery] = useState("");
  const activeSearchQuery = searchQuery ?? internalSearchQuery;
  const handleSearchChange = onSearchChange ?? setInternalSearchQuery;
  const deferredSearchQuery = useDeferredValue(activeSearchQuery);

  return (
    <View style={styles.content}>
      <QueryInput
        searchQuery={activeSearchQuery}
        onSearchChange={handleSearchChange}
      />
      <CoursesSearchResultDisplay
        searchQuery={deferredSearchQuery}
        courses={courses}
        starredIds={starredIds}
        loading={loading}
        onSelectCourse={onSelectCourse}
        onToggleStar={onToggleStar}
        personalizedList={personalizedList}
        onSelectPersonalized={onSelectPersonalized}
      />
    </View>
  );
}

type QueryInputProps = {
  searchQuery: string;
  onSearchChange: (query: string) => void;
};
function QueryInput({ searchQuery, onSearchChange }: QueryInputProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  const { t } = useTranslation();
  return (
    <View>
      <Text style={styles.pageTitle}>{t("untis.courseSelection.title")}</Text>
      <TextInput
        style={styles.searchInput}
        placeholder={t("untis.courseSelection.search_placeholder")}
        value={searchQuery}
        onChangeText={onSearchChange}
        autoCapitalize="none"
        placeholderTextColor={colors.textSecondary}
      />
    </View>
  );
}

function createSections(
  { starredCourses, otherCourses }: ReturnType<typeof applyCourseQuery>,
  personalizedList?: PersonalizedListEntry[],
  onSelectPersonalized?: (id: string) => void,
) {
  const sections: SearchResultSection[] = [];

  if (personalizedList?.length && onSelectPersonalized) {
    sections.push({
      title: "untis.courseSelection.personalized",
      data: personalizedList.map((personalized) => ({
        key: `personalized-${personalized.id}`,
        type: "personalized" as const,
        personalized,
      })),
    });
  }

  if (starredCourses.length > 0) {
    sections.push({
      title: "untis.courseSelection.favorites",
      data: starredCourses.map((course) => ({
        key: `starred-${course.id}`,
        type: "course" as const,
        course,
        isStarred: true,
      })),
    });
  }

  if (otherCourses.length > 0) {
    sections.push({
      title: "untis.courseSelection.all_courses",
      data: otherCourses.map((course) => ({
        key: `course-${course.id}`,
        type: "course" as const,
        course,
        isStarred: false,
      })),
    });
  }

  return sections;
}

type CoursesSearchResultDisplayProps = {
  courses: CourseSelectionProps["courses"];
  starredIds: CourseSelectionProps["starredIds"];
  searchQuery: string;
  loading: CourseSelectionProps["loading"];
  onSelectCourse: CourseSelectionProps["onSelectCourse"];
  onToggleStar: CourseSelectionProps["onToggleStar"];
  personalizedList?: PersonalizedListEntry[];
  onSelectPersonalized?: (id: string) => void;
};
function CoursesSearchResultDisplay({
  loading,
  courses,
  starredIds,
  searchQuery,
  onSelectCourse,
  onToggleStar,
  personalizedList,
  onSelectPersonalized,
}: CoursesSearchResultDisplayProps) {
  const { t } = useTranslation();
  const { colors } = useAppTheme();
  const styles = createStyles(colors);

  if (loading) {
    return (
      <ActivityIndicator
        size="large"
        color={colors.primary}
        style={{ marginTop: 20 }}
      />
    );
  }

  const searchResult = applyCourseQuery(searchQuery, starredIds, courses);

  const sections = createSections(
    searchResult,
    personalizedList,
    onSelectPersonalized,
  );

  return (
    <SectionList
      sections={sections}
      keyExtractor={(item) => item.key}
      renderItem={({ item }) => {
        if (item.type === "personalized") {
          if (!onSelectPersonalized) {
            return null;
          }
          return (
            <PersonalizedItem
              personalized={item.personalized}
              onSelectPersonalized={onSelectPersonalized}
            />
          );
        }

        return (
          <CourseItem
            course={item.course}
            isStarred={item.isStarred}
            onSelectCourse={onSelectCourse}
            onToggleStar={onToggleStar}
          />
        );
      }}
      renderSectionHeader={({ section: { title } }) => (
        <Text style={styles.sectionHeader}>{t(title)}</Text>
      )}
      ListEmptyComponent={
        <Text style={styles.emptyText}>
          {t("untis.courseSelection.no_courses")}
        </Text>
      }
      stickySectionHeadersEnabled={false}
    />
  );
}

function PersonalizedItem({
  personalized: { id, name, baseClassName },
  onSelectPersonalized,
}: {
  personalized: PersonalizedListEntry;
  onSelectPersonalized: (id: string) => void;
}) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);

  return (
    <View style={styles.courseItemRow}>
      <Pressable
        style={styles.courseItem}
        onPress={() => onSelectPersonalized(id)}
      >
        <Text style={styles.courseName}>{name}</Text>
        <Text style={styles.courseLongName}>{baseClassName}</Text>
      </Pressable>
      <View style={styles.starButton}>
        <Text style={styles.starIcon}>›</Text>
      </View>
    </View>
  );
}
type CourseItemProps = {
  course: CourseInfo;
  isStarred: boolean;
  onSelectCourse: CourseSelectionProps["onSelectCourse"];
  onToggleStar: CourseSelectionProps["onToggleStar"];
};

function CourseItem({
  course,
  isStarred,
  onSelectCourse,
  onToggleStar,
}: CourseItemProps) {
  const { colors } = useAppTheme();
  const styles = createStyles(colors);
  return (
    <View key={course.id} style={styles.courseItemRow}>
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
      backgroundColor: colors.background,
    },
    courseItemRow: {
      flexDirection: "row",
      alignItems: "center",
      backgroundColor: colors.cardBackground,
      borderBottomColor: colors.border,
      borderBottomWidth: 1,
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
    emptyText: {
      textAlign: "center",
      marginTop: 40,
      color: colors.textSecondary,
    },
  });
