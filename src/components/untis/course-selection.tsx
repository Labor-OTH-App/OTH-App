import { FontSize, Spacing } from "@/constants/design";
import { useAppTheme } from "@/contexts/theme-context";
import { applyCourseQuery } from "@/utils/untis-courses";
import {
  PageTitle,
  RowItem,
  SectionHeader,
  SettingsCard,
  TextField,
} from "@/components/ui/shared";
import { Ionicons } from "@expo/vector-icons";
import { useDeferredValue, useState } from "react";
import { useTranslation } from "react-i18next";
import {
  ActivityIndicator,
  Pressable,
  SectionList,
  StyleSheet,
  Text,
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
  const [internalSearchQuery, setInternalSearchQuery] = useState("");
  const activeSearchQuery = searchQuery ?? internalSearchQuery;
  const handleSearchChange = onSearchChange ?? setInternalSearchQuery;
  const deferredSearchQuery = useDeferredValue(activeSearchQuery);
  const { t } = useTranslation();

  return (
    <View style={styles.content}>
      <PageTitle>{t("untis.courseSelection.title")}</PageTitle>
      <View style={styles.searchWrap}>
        <TextField
          placeholder={t("untis.courseSelection.search_placeholder")}
          value={activeSearchQuery}
          onChangeText={handleSearchChange}
          autoCapitalize="none"
          autoCorrect={false}
        />
      </View>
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

  if (loading) {
    return (
      <ActivityIndicator
        size="large"
        color={colors.primary}
        style={styles.loading}
      />
    );
  }

  const searchResult = applyCourseQuery(searchQuery, starredIds, courses);
  const sections = createSections(
    searchResult,
    personalizedList,
    onSelectPersonalized,
  );

  if (sections.length === 0) {
    return (
      <Text style={[styles.emptyText, { color: colors.textSecondary }]}>
        {t("untis.courseSelection.no_courses")}
      </Text>
    );
  }

  return (
    <SectionList
      style={styles.list}
      contentContainerStyle={styles.listContent}
      sections={sections.map((section) => ({
        title: section.title,
        rows: section.data,
        data: [{ key: section.title }],
      }))}
      keyExtractor={(item) => item.key}
      stickySectionHeadersEnabled={false}
      keyboardShouldPersistTaps="handled"
      showsVerticalScrollIndicator={false}
      renderSectionHeader={({ section }) => (
        <SectionHeader label={t(section.title)} />
      )}
      renderItem={({ section }) => (
        <SettingsCard>
          {section.rows.map((item, index) => {
            const hideDivider = index === section.rows.length - 1;
            if (item.type === "personalized") {
              if (!onSelectPersonalized) {
                return null;
              }
              return (
                <PersonalizedItem
                  key={item.key}
                  personalized={item.personalized}
                  hideDivider={hideDivider}
                  onSelectPersonalized={onSelectPersonalized}
                />
              );
            }

            return (
              <CourseItem
                key={item.key}
                course={item.course}
                isStarred={item.isStarred}
                hideDivider={hideDivider}
                onSelectCourse={onSelectCourse}
                onToggleStar={onToggleStar}
              />
            );
          })}
        </SettingsCard>
      )}
    />
  );
}

function PersonalizedItem({
  personalized: { id, name, baseClassName },
  hideDivider,
  onSelectPersonalized,
}: {
  personalized: PersonalizedListEntry;
  hideDivider: boolean;
  onSelectPersonalized: (id: string) => void;
}) {
  return (
    <RowItem
      label={name}
      subtitle={baseClassName}
      hideDivider={hideDivider}
      onPress={() => onSelectPersonalized(id)}
    />
  );
}

type CourseItemProps = {
  course: CourseInfo;
  isStarred: boolean;
  hideDivider: boolean;
  onSelectCourse: CourseSelectionProps["onSelectCourse"];
  onToggleStar: CourseSelectionProps["onToggleStar"];
};

function CourseItem({
  course,
  isStarred,
  hideDivider,
  onSelectCourse,
  onToggleStar,
}: CourseItemProps) {
  const { colors } = useAppTheme();
  return (
    <RowItem
      label={course.name}
      subtitle={course.longName}
      hideDivider={hideDivider}
      onPress={() => onSelectCourse(course)}
    >
      <Pressable
        onPress={() => onToggleStar(course.id)}
        hitSlop={8}
        style={styles.starButton}
      >
        <Ionicons
          name={isStarred ? "star" : "star-outline"}
          size={22}
          color={colors.primary}
        />
      </Pressable>
    </RowItem>
  );
}

const styles = StyleSheet.create({
  content: {
    flex: 1,
  },
  searchWrap: {
    marginHorizontal: Spacing.base,
    marginBottom: Spacing.md,
  },
  list: {
    flex: 1,
  },
  listContent: {
    paddingBottom: Spacing.xxl,
  },
  loading: {
    marginTop: Spacing.lg,
  },
  starButton: {
    paddingLeft: Spacing.sm,
  },
  emptyText: {
    textAlign: "center",
    marginTop: Spacing.xxl,
    fontSize: FontSize.base,
  },
});
