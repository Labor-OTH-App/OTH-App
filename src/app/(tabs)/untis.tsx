import {
  CourseInfo,
  CourseSelection,
} from "@/components/untis/course-selection";
import {
  CustomizationScreen,
  SubjectEntry,
} from "@/components/untis/customization";
import { LoginForm } from "@/components/untis/login-form";
import {
  BUILDINGS,
  RoomInfo,
  RoomSearch,
} from "@/components/untis/room-search";
import { TimetableView } from "@/components/untis/timetable-view";
import { ActiveView, ViewSwitch } from "@/components/untis/view-switch";
import { useWebUntisAuth } from "@/contexts/auth-context";
import { useAppTheme } from "@/contexts/theme-context";
import { WebUntisClient } from "@/services/webuntis-client";
import {
  formatDateToUntis,
  formatTimeToUntis,
  getMonday,
  parseUntisDateTime,
} from "@/utils/untis-helpers";
import {
  clearCredentials,
  clearCustomization,
  CustomCourse,
  Customization,
  defaultCustomization,
  loadCoursePrefs,
  loadCredentials,
  loadCustomization,
  loadStarredCourses,
  saveCoursePrefs,
  saveCredentials,
  saveCustomization,
  saveStarredCourses,
} from "@/utils/untis-storage";
import React, { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { useTranslation } from "react-i18next";
import { ActivityIndicator, Alert, StyleSheet, View } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";

// Color palette for different courses/subjects
const COURSE_COLORS = [
  "#4A90A4", // Teal blue
  "#7B68EE", // Medium slate blue
  "#E57373", // Light red
  "#81C784", // Light green
  "#FFB74D", // Orange
  "#64B5F6", // Light blue
  "#BA68C8", // Light purple
  "#4DB6AC", // Teal
  "#FF8A65", // Deep orange
  "#A1887F", // Brown
  "#90A4AE", // Blue grey
  "#F06292", // Pink
];

export default function UntisScreen() {
  const { colors } = useAppTheme();
  const { logoutTrigger } = useWebUntisAuth();

  // Auth state
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [saveCredentialsEnabled, setSaveCredentialsEnabled] = useState(false);
  const [isLoggedIn, setIsLoggedIn] = useState(false);
  const [loading, setLoading] = useState(false);
  const [initialLoading, setInitialLoading] = useState(true);

  // Client
  const [client] = useState(new WebUntisClient());

  // Course state
  const [classId, setClassId] = useState<string | null>(null);
  const [selectedCourseName, setSelectedCourseName] = useState("");
  const [availableCourses, setAvailableCourses] = useState<CourseInfo[]>([]);
  const [showCourseSelection, setShowCourseSelection] = useState(false);
  const [courseSearchQuery, setCourseSearchQuery] = useState("");
  const [starredCourseIds, setStarredCourseIds] = useState<Set<number>>(
    new Set(),
  );

  // View state
  const [activeView, setActiveView] = useState<ActiveView>("stundenplan");

  // Customization state (hide/rename subjects, custom courses, custom name)
  const [customization, setCustomization] = useState<Customization>(
    defaultCustomization(),
  );
  const [showCustomization, setShowCustomization] = useState(false);

  // Timetable state
  const [events, setEvents] = useState<any[]>([]);
  const [currentDate] = useState(new Date());
  const pivotDate = getMonday(currentDate);
  const calendarRef = useRef<any>(null);
  const [loadedWeeks, setLoadedWeeks] = useState<Set<string>>(new Set());

  // Subject color tracking (per component instance)
  const subjectColorMapRef = useRef(new Map<number, string>());
  const colorIndexRef = useRef(0);

  const getColorForSubject = useCallback((subjectId: number): string => {
    const map = subjectColorMapRef.current;
    if (!map.has(subjectId)) {
      map.set(
        subjectId,
        COURSE_COLORS[colorIndexRef.current % COURSE_COLORS.length],
      );
      colorIndexRef.current++;
    }
    return map.get(subjectId)!;
  }, []);

  const resetSubjectColors = useCallback((): void => {
    subjectColorMapRef.current.clear();
    colorIndexRef.current = 0;
  }, []);

  // Room search state
  const [roomSearchDate, setRoomSearchDate] = useState(new Date());
  const [roomStartTime, setRoomStartTime] = useState(() => {
    const d = new Date();
    d.setHours(8, 0, 0, 0);
    return d;
  });
  const [roomEndTime, setRoomEndTime] = useState(() => {
    const d = new Date();
    d.setHours(10, 0, 0, 0);
    return d;
  });
  const [selectedBuilding, setSelectedBuilding] = useState("");
  const [freeRooms, setFreeRooms] = useState<RoomInfo[]>([]);
  const [roomSearchLoading, setRoomSearchLoading] = useState(false);
  const [roomSearchPerformed, setRoomSearchPerformed] = useState(false);
  const [showDatePicker, setShowDatePicker] = useState(false);
  const [showStartTimePicker, setShowStartTimePicker] = useState(false);
  const [showEndTimePicker, setShowEndTimePicker] = useState(false);

  const { t } = useTranslation();

  const fetchTimetableForClass = useCallback(
    async (courseId: string, forDate?: Date, isBackground = false) => {
      if (!isBackground) setLoading(true);

      try {
        const dateToUse = forDate || currentDate;
        const monday = getMonday(dateToUse);
        const endDate = new Date(monday);
        endDate.setDate(monday.getDate() + 6);

        const start = formatDateToUntis(monday);
        const end = formatDateToUntis(endDate);

        const weekKey = monday.toISOString().split("T")[0];
        setLoadedWeeks((prev) => new Set([...prev, weekKey]));

        const lessons = await client.getTimetable(
          parseInt(courseId),
          start,
          end,
        );

        const newEvents = lessons.map((lesson: any, index: number) => {
          const sTime = parseUntisDateTime(lesson.date, lesson.startTime);
          const eTime = parseUntisDateTime(lesson.date, lesson.endTime);

          let title = "Unknown";
          let fullTitle = "Unknown";
          let subjectId = 0;
          if (lesson.su?.length > 0) {
            const su = lesson.su[0];
            title = su.name || "Subject";
            fullTitle = su.longname || su.name || "Subject";
            subjectId = su.id || 0;
          }

          let location = "";
          if (lesson.ro?.length > 0) {
            location = lesson.ro
              .map((r: any) => r.name || "")
              .filter(Boolean)
              .join(", ");
          }

          const activityType = lesson.activityType || "";

          const eventId = lesson.id
            ? `lesson-${lesson.id}`
            : `${lesson.date}-${lesson.startTime}-${lesson.endTime}-${lesson.su?.[0]?.id || "x"}-${lesson.ro?.[0]?.id || "x"}-${index}`;

          const eventColor = subjectId
            ? getColorForSubject(subjectId)
            : colors.primary;

          return {
            id: eventId,
            title,
            fullTitle,
            start: { dateTime: sTime.toISOString() },
            end: { dateTime: eTime.toISOString() },
            location,
            activityType,
            color: eventColor,
            subjectId,
            rawName: title,
          };
        });

        setEvents((prev) => {
          const existingIds = new Set(prev.map((e) => e.id));
          const uniqueNewEvents = newEvents.filter(
            (e) => !existingIds.has(e.id),
          );
          return [...prev, ...uniqueNewEvents];
        });
      } catch (e: any) {
        if (!isBackground) {
          Alert.alert(t("errors.fetch_failed"), e.message);
        } else {
          console.error("Background fetch failed:", e.message);
        }
      } finally {
        if (!isBackground) setLoading(false);
      }
    },
    [client, currentDate, colors.primary, t, getColorForSubject],
  );

  const loadSavedData = useCallback(async () => {
    try {
      const creds = await loadCredentials();
      if (creds) {
        setUsername(creds.username);
        setPassword(creds.password);
        setSaveCredentialsEnabled(true);

        // Auto-login with saved credentials
        try {
          await client.login(creds.username, creds.password);
          setIsLoggedIn(true);

          // Load course preferences and fetch timetable if available
          const coursePrefs = await loadCoursePrefs();
          if (coursePrefs) {
            setClassId(coursePrefs.classId);
            setSelectedCourseName(coursePrefs.courseName);
            // Directly call fetch — no setTimeout needed since we pass the ID directly
            fetchTimetableForClass(coursePrefs.classId);
          }
        } catch (loginError) {
          console.error("Auto-login failed:", loginError);
        }
      }

      const starred = await loadStarredCourses();
      setStarredCourseIds(starred);

      const cust = await loadCustomization();
      setCustomization(cust);
    } catch (e) {
      console.error("Failed to load saved data:", e);
    } finally {
      setInitialLoading(false);
    }
  }, [client, fetchTimetableForClass]);

  // Load saved data on mount
  useEffect(() => {
    loadSavedData();
  }, [loadSavedData]);

  // Handle logout from settings
  useEffect(() => {
    if (logoutTrigger > 0) {
      resetState();
    }
  }, [logoutTrigger]);

  const resetState = () => {
    setUsername("");
    setPassword("");
    setSaveCredentialsEnabled(false);
    setIsLoggedIn(false);
    setEvents([]);
    setClassId(null);
    setSelectedCourseName("");
    setShowCourseSelection(false);
    setShowCustomization(false);
  };

  const handleLogin = async () => {
    if (!username.trim() || !password.trim()) {
      Alert.alert(t("errors.fetch_failed"), t("untis.login.enter_credentials"));
      return;
    }

    setLoading(true);
    try {
      await client.login(username, password);

      if (saveCredentialsEnabled) {
        await saveCredentials(username, password);
      } else {
        await clearCredentials();
      }

      setIsLoggedIn(true);

      if (classId) {
        fetchTimetableForClass(classId);
      } else {
        fetchAvailableCourses();
      }
    } catch (e: any) {
      Alert.alert(t("untis.login.login_failed_title"), e.message);
    } finally {
      setLoading(false);
    }
  };

  const fetchAvailableCourses = async () => {
    setLoading(true);
    try {
      const classes = await client.getClasses();
      const courses: CourseInfo[] = classes.map((c: any) => ({
        id: c.id,
        name: c.name,
        longName: c.longName || c.name,
      }));
      courses.sort((a, b) => a.name.localeCompare(b.name));
      setAvailableCourses(courses);
      setShowCourseSelection(true);
    } catch (e: any) {
      Alert.alert(t("errors.failed_to_load_courses"), e.message);
    } finally {
      setLoading(false);
    }
  };

  const selectCourse = async (course: CourseInfo) => {
    setClassId(course.id.toString());
    setSelectedCourseName(course.name);
    setShowCourseSelection(false);
    setEvents([]);
    setLoadedWeeks(new Set());
    resetSubjectColors();

    await saveCoursePrefs(course.id.toString(), course.name);
    fetchTimetableForClass(course.id.toString());
  };

  const handleDateChanged = useCallback(
    (date: string) => {
      const newDate = new Date(date);
      const monday = getMonday(newDate);
      const weekKey = monday.toISOString().split("T")[0];

      if (!loadedWeeks.has(weekKey) && classId && isLoggedIn) {
        setLoadedWeeks((prev) => new Set([...prev, weekKey]));
        fetchTimetableForClass(classId, monday, true);
      }
    },
    [loadedWeeks, classId, isLoggedIn, fetchTimetableForClass],
  );

  const handleRefresh = () => {
    setLoadedWeeks(new Set());
    setEvents([]);
    if (classId) fetchTimetableForClass(classId);
  };

  const handleChangeCourse = () => {
    setShowCourseSelection(true);
    fetchAvailableCourses();
  };

  const handleToggleStar = async (courseId: number) => {
    const newStarred = new Set(starredCourseIds);
    if (newStarred.has(courseId)) {
      newStarred.delete(courseId);
    } else {
      newStarred.add(courseId);
    }
    setStarredCourseIds(newStarred);
    await saveStarredCourses(newStarred);
  };

  const searchFreeRooms = async () => {
    setRoomSearchLoading(true);
    setRoomSearchPerformed(true);

    try {
      const dateUntis = formatDateToUntis(roomSearchDate);
      const startTime = formatTimeToUntis(
        roomStartTime.getHours(),
        roomStartTime.getMinutes(),
      );
      const endTime = formatTimeToUntis(
        roomEndTime.getHours(),
        roomEndTime.getMinutes(),
      );

      // Use efficient method that fetches class timetables instead of individual room timetables
      // This reduces API calls from ~100 (one per room) to ~20-30 (one per class)
      const freeRoomsList = await client.findFreeRooms(
        dateUntis,
        startTime,
        endTime,
      );

      let rooms: RoomInfo[] = freeRoomsList.map((room) => ({
        id: room.id,
        name: room.name,
        longName: room.longName,
      }));

      // Filter by building if selected
      if (selectedBuilding) {
        const buildingConfig = BUILDINGS.find(
          (b) => b.code === selectedBuilding,
        );
        if (buildingConfig && buildingConfig.codes.length > 0) {
          rooms = rooms.filter((room) =>
            buildingConfig.codes.some((code) =>
              room.name.toUpperCase().startsWith(code.toUpperCase()),
            ),
          );
        }
      }

      rooms.sort((a, b) => a.name.localeCompare(b.name));
      setFreeRooms(rooms);
    } catch (e: any) {
      Alert.alert(t("errors.search_failed"), e.message);
    } finally {
      setRoomSearchLoading(false);
    }
  };

  const handleViewChange = (view: ActiveView) => {
    setActiveView(view);
    if (view === "raumsuche") {
      setRoomSearchPerformed(false);
      setFreeRooms([]);
    }
  };

  // Unique list of subjects currently in the timetable (for the Customize screen).
  const subjectList = useMemo<SubjectEntry[]>(() => {
    const map = new Map<number, SubjectEntry>();
    for (const ev of events) {
      const sid = ev.subjectId as number | undefined;
      if (!sid || map.has(sid)) continue;
      const rawName = (ev.rawName as string) || ev.title;
      map.set(sid, {
        id: sid,
        name: rawName,
        displayName: customization.renamedSubjects[sid] ?? rawName,
      });
    }
    return [...map.values()].sort((a, b) =>
      a.displayName.localeCompare(b.displayName),
    );
  }, [events, customization.renamedSubjects]);

  // Events passed to the calendar: filtered, renamed, merged with custom courses.
  const visibleEvents = useMemo(() => {
    const hidden = new Set(customization.hiddenSubjectIds);
    const renamed = customization.renamedSubjects;
    const filtered = events
      .filter((e) => !e.subjectId || !hidden.has(e.subjectId))
      .map((e) => {
        const override = e.subjectId ? renamed[e.subjectId] : undefined;
        if (!override) return e;
        return { ...e, title: override, fullTitle: override };
      });
    const custom = generateCustomEvents(
      customization.customCourses,
      loadedWeeks,
      colors.primary,
    );
    return [...filtered, ...custom];
  }, [events, customization, loadedWeeks, colors.primary]);

  // Persists a customization change and updates local state.
  const handleCustomizationChange = async (next: Customization) => {
    setCustomization(next);
    await saveCustomization(next);
  };

  // Clears all customizations and returns to the default view.
  const handleCustomizationReset = async () => {
    await clearCustomization();
    setCustomization(defaultCustomization());
  };

  const styles = createStyles(colors);

  // Loading state
  if (initialLoading) {
    return (
      <SafeAreaView style={styles.container}>
        <View style={styles.loadingContainer}>
          <ActivityIndicator size="large" color={colors.primary} />
        </View>
      </SafeAreaView>
    );
  }

  // Login screen
  if (!isLoggedIn) {
    return (
      <LoginForm
        username={username}
        password={password}
        saveCredentials={saveCredentialsEnabled}
        loading={loading}
        onUsernameChange={setUsername}
        onPasswordChange={setPassword}
        onSaveCredentialsChange={setSaveCredentialsEnabled}
        onLogin={handleLogin}
      />
    );
  }

  // Course selection screen
  if (showCourseSelection) {
    return (
      <CourseSelection
        courses={availableCourses}
        starredIds={starredCourseIds}
        searchQuery={courseSearchQuery}
        loading={loading}
        onSearchChange={setCourseSearchQuery}
        onSelectCourse={selectCourse}
        onToggleStar={handleToggleStar}
      />
    );
  }

  // Customize screen
  if (showCustomization) {
    return (
      <CustomizationScreen
        customization={customization}
        subjects={subjectList}
        onChange={handleCustomizationChange}
        onReset={handleCustomizationReset}
        onClose={() => setShowCustomization(false)}
      />
    );
  }

  // Main screen
  return (
    <SafeAreaView style={styles.container}>
      <ViewSwitch activeView={activeView} onViewChange={handleViewChange} />

      {activeView === "stundenplan" && (
        <TimetableView
          courseName={customization.customName || selectedCourseName}
          events={visibleEvents}
          loading={loading}
          pivotDate={pivotDate}
          calendarRef={calendarRef}
          onDateChanged={handleDateChanged}
          onChangeCourse={handleChangeCourse}
          onRefresh={handleRefresh}
          onCustomize={() => setShowCustomization(true)}
        />
      )}

      {activeView === "raumsuche" && (
        <RoomSearch
          date={roomSearchDate}
          startTime={roomStartTime}
          endTime={roomEndTime}
          selectedBuilding={selectedBuilding}
          freeRooms={freeRooms}
          loading={roomSearchLoading}
          searchPerformed={roomSearchPerformed}
          showDatePicker={showDatePicker}
          showStartTimePicker={showStartTimePicker}
          showEndTimePicker={showEndTimePicker}
          onDateChange={setRoomSearchDate}
          onStartTimeChange={setRoomStartTime}
          onEndTimeChange={setRoomEndTime}
          onBuildingChange={setSelectedBuilding}
          onSearch={searchFreeRooms}
          onShowDatePicker={setShowDatePicker}
          onShowStartTimePicker={setShowStartTimePicker}
          onShowEndTimePicker={setShowEndTimePicker}
        />
      )}
    </SafeAreaView>
  );
}

const createStyles = (colors: ReturnType<typeof useAppTheme>["colors"]) =>
  StyleSheet.create({
    container: {
      flex: 1,
      backgroundColor: colors.background,
    },
    loadingContainer: {
      flex: 1,
      justifyContent: "center",
      alignItems: "center",
    },
  });

// Builds weekly recurring calendar events from the user's custom courses.
function generateCustomEvents(
  customCourses: CustomCourse[],
  loadedWeeks: Set<string>,
  defaultColor: string,
): any[] {
  const out: any[] = [];
  for (const weekKey of loadedWeeks) {
    const monday = new Date(weekKey);
    if (isNaN(monday.getTime())) continue;
    for (const c of customCourses) {
      const date = new Date(monday);
      date.setDate(monday.getDate() + (c.dayOfWeek - 1));
      const [sh, sm] = c.startTime.split(":").map((n) => parseInt(n, 10));
      const [eh, em] = c.endTime.split(":").map((n) => parseInt(n, 10));
      if ([sh, sm, eh, em].some((v) => isNaN(v))) continue;
      const start = new Date(date);
      start.setHours(sh, sm, 0, 0);
      const end = new Date(date);
      end.setHours(eh, em, 0, 0);
      out.push({
        id: `custom-${c.id}-${weekKey}`,
        title: c.title,
        fullTitle: c.title,
        start: { dateTime: start.toISOString() },
        end: { dateTime: end.toISOString() },
        location: c.location ?? "",
        activityType: "custom",
        color: c.color ?? defaultColor,
      });
    }
  }
  return out;
}
