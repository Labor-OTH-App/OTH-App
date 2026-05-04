import {
  CourseInfo,
  CourseSelection,
} from "@/components/untis/course-selection";
import { LoginForm } from "@/components/untis/login-form";
import {
  AddSubjectModal,
  AddSubjectPayload,
  TextPromptModal,
} from "@/components/untis/personalized-modals";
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
  CustomCourse,
  deletePersonalized,
  loadCoursePrefs,
  loadCredentials,
  loadPersonalized,
  loadStarredCourses,
  makePersonalized,
  PersonalizedCalendar,
  resetPersonalized,
  saveCoursePrefs,
  saveCredentials,
  savePersonalized,
  saveStarredCourses,
} from "@/utils/untis-storage";
import React, { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { useTranslation } from "react-i18next";
import { ActivityIndicator, Alert, Pressable, StyleSheet, Text, View } from "react-native";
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

  // Personalized calendar state — null until the user creates one.
  const [personalized, setPersonalized] = useState<PersonalizedCalendar | null>(
    null,
  );
  const [viewingPC, setViewingPC] = useState(false);

  // Modal state for the personalized prompts (name, rename, add).
  const [pcNameModal, setPcNameModal] = useState(false);
  const [renameModal, setRenameModal] = useState<{
    visible: boolean;
    subjectId: number;
    current: string;
  }>({ visible: false, subjectId: 0, current: "" });
  const [addModal, setAddModal] = useState<{
    visible: boolean;
    day: number;
    start: string;
    end: string;
  }>({ visible: false, day: 1, start: "08:00", end: "09:30" });

  // Action queued while we ask the user to name their personalized calendar.
  type PendingAction =
    | { type: "hide"; subjectId: number }
    | { type: "rename"; subjectId: number; currentName: string }
    | { type: "add"; day: number; start: string; end: string };
  const [pendingAction, setPendingAction] = useState<PendingAction | null>(
    null,
  );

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

      const pc = await loadPersonalized();
      setPersonalized(pc);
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
    setViewingPC(false);
    setPersonalized(null);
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
    setViewingPC(false);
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

  // Events passed to the calendar — overrides apply ONLY in the personalized view.
  const visibleEvents = useMemo(() => {
    if (!viewingPC || !personalized) return events;
    return buildPersonalizedEvents(
      events,
      personalized,
      loadedWeeks,
      colors.primary,
    );
  }, [events, viewingPC, personalized, loadedWeeks, colors.primary]);

  // True when the user is allowed to add/hide/rename in the current view.
  const canEdit = viewingPC || !personalized;

  // Header label: PC name when viewing the PC, otherwise the regular course name.
  const displayName =
    viewingPC && personalized ? personalized.name : selectedCourseName;

  // Switches the timetable into the personalized-calendar view (refetches if base differs).
  const handleEnterPC = () => {
    if (!personalized) return;
    if (classId !== personalized.baseClassId) {
      setClassId(personalized.baseClassId);
      setSelectedCourseName(personalized.baseClassName);
      setEvents([]);
      setLoadedWeeks(new Set());
      resetSubjectColors();
      fetchTimetableForClass(personalized.baseClassId);
    }
    setViewingPC(true);
  };

  // Leaves the PC view and returns to the underlying base course (raw, no overrides).
  const handleLeavePC = () => {
    setViewingPC(false);
  };

  // Wipes hides/renames/custom courses, keeping the PC and its name.
  const handleResetPC = () => {
    Alert.alert(
      t("untis.personalize.reset_title"),
      t("untis.personalize.reset_message"),
      [
        { text: t("untis.personalize.cancel"), style: "cancel" },
        {
          text: t("untis.personalize.reset"),
          style: "destructive",
          onPress: async () => {
            const fresh = await resetPersonalized();
            setPersonalized(fresh);
          },
        },
      ],
    );
  };

  // Deletes the personalized calendar entirely and returns to the base course view.
  const handleDeletePC = () => {
    Alert.alert(
      t("untis.personalize.delete_title"),
      t("untis.personalize.delete_message"),
      [
        { text: t("untis.personalize.cancel"), style: "cancel" },
        {
          text: t("untis.personalize.delete"),
          style: "destructive",
          onPress: async () => {
            await deletePersonalized();
            setPersonalized(null);
            setViewingPC(false);
          },
        },
      ],
    );
  };

  // Either runs the queued action immediately, or asks for a PC name first.
  const dispatchAction = (action: PendingAction) => {
    if (!classId) return;
    if (!personalized) {
      setPendingAction(action);
      setPcNameModal(true);
      return;
    }
    runAction(action, personalized);
  };

  // Applies a hide/rename/add action against the given PC (in-memory + persisted).
  const runAction = (action: PendingAction, pc: PersonalizedCalendar) => {
    if (action.type === "hide") {
      const next: PersonalizedCalendar = {
        ...pc,
        hiddenSubjectIds: Array.from(
          new Set([...pc.hiddenSubjectIds, action.subjectId]),
        ),
      };
      setPersonalized(next);
      savePersonalized(next);
    } else if (action.type === "rename") {
      setRenameModal({
        visible: true,
        subjectId: action.subjectId,
        current: action.currentName,
      });
    } else if (action.type === "add") {
      setAddModal({
        visible: true,
        day: action.day,
        start: action.start,
        end: action.end,
      });
    }
  };

  // Saves the new PC under the user-supplied name, then runs the queued action.
  const handlePCNameSubmit = async (rawName: string) => {
    const name = rawName.trim() || t("untis.personalize.default_name");
    if (!classId) {
      setPcNameModal(false);
      return;
    }
    const created = makePersonalized(name, classId, selectedCourseName);
    setPersonalized(created);
    await savePersonalized(created);
    setPcNameModal(false);
    setViewingPC(true);
    if (pendingAction) {
      runAction(pendingAction, created);
      setPendingAction(null);
    }
  };

  // Closes the name modal and discards the queued action.
  const handlePCNameCancel = () => {
    setPcNameModal(false);
    setPendingAction(null);
  };

  // Persists the rename for a subject inside the PC.
  const handleRenameSubmit = (rawValue: string) => {
    const trimmed = rawValue.trim();
    if (!personalized) {
      setRenameModal({ visible: false, subjectId: 0, current: "" });
      return;
    }
    const renames = { ...personalized.renames };
    if (trimmed === "") {
      delete renames[renameModal.subjectId];
    } else {
      renames[renameModal.subjectId] = trimmed;
    }
    const next: PersonalizedCalendar = { ...personalized, renames };
    setPersonalized(next);
    savePersonalized(next);
    setRenameModal({ visible: false, subjectId: 0, current: "" });
  };

  // Adds the user-typed subject to the PC's custom courses.
  const handleAddSubmit = (payload: AddSubjectPayload) => {
    if (!personalized) {
      setAddModal({ ...addModal, visible: false });
      return;
    }
    const course: CustomCourse = {
      id: `cc-${Date.now()}-${Math.floor(Math.random() * 10000)}`,
      title: payload.title,
      location: payload.location,
      dayOfWeek: payload.dayOfWeek,
      startTime: payload.startTime,
      endTime: payload.endTime,
    };
    const next: PersonalizedCalendar = {
      ...personalized,
      customCourses: [...personalized.customCourses, course],
    };
    setPersonalized(next);
    savePersonalized(next);
    setAddModal({ ...addModal, visible: false });
  };

  // Shows the subject popup; in editable views it offers Hide and Rename.
  const handlePressEvent = (event: any) => {
    const startDate = new Date(event.start.dateTime);
    const endDate = new Date(event.end.dateTime);
    const start = startDate.toLocaleTimeString([], {
      hour: "2-digit",
      minute: "2-digit",
    });
    const end = endDate.toLocaleTimeString([], {
      hour: "2-digit",
      minute: "2-digit",
    });
    const lines: string[] = [`🕐 ${start} - ${end}`];
    if (event.location) lines.push(`📍 ${event.location}`);
    const title = event.fullTitle || event.title || "";

    const isCustom = event.activityType === "custom";
    const subjectId = event.subjectId as number | undefined;

    if (isCustom && viewingPC && personalized) {
      Alert.alert(title, lines.join("\n"), [
        { text: t("untis.personalize.close"), style: "cancel" },
        {
          text: t("untis.personalize.remove_custom"),
          style: "destructive",
          onPress: () => removeCustomCourse(event.id),
        },
      ]);
      return;
    }

    if (canEdit && subjectId) {
      const currentName = personalized?.renames?.[subjectId] ?? title;
      Alert.alert(title, lines.join("\n"), [
        { text: t("untis.personalize.close"), style: "cancel" },
        {
          text: t("untis.personalize.hide"),
          onPress: () => dispatchAction({ type: "hide", subjectId }),
        },
        {
          text: t("untis.personalize.rename"),
          onPress: () =>
            dispatchAction({
              type: "rename",
              subjectId,
              currentName,
            }),
        },
      ]);
      return;
    }

    Alert.alert(title, lines.join("\n"));
  };

  // Removes a custom course (id like "custom-<ccId>-<weekKey>") from the PC.
  const removeCustomCourse = (eventId: string) => {
    if (!personalized) return;
    const match = /^custom-(cc-\d+-\d+)-/.exec(eventId);
    const ccId = match ? match[1] : null;
    if (!ccId) return;
    const next: PersonalizedCalendar = {
      ...personalized,
      customCourses: personalized.customCourses.filter((c) => c.id !== ccId),
    };
    setPersonalized(next);
    savePersonalized(next);
  };

  // Opens the Add modal pre-filled from the empty slot the user tapped (1.5h default).
  const handlePressEmpty = (date: Date) => {
    if (!canEdit) return;
    const jsDay = date.getDay(); // 0 = Sunday, 1 = Monday...
    const day = jsDay === 0 ? 7 : jsDay; // map to 1..7 with Monday = 1
    const sh = date.getHours();
    const sm = date.getMinutes();
    const startStr = `${String(sh).padStart(2, "0")}:${String(sm).padStart(2, "0")}`;
    const endDate = new Date(date.getTime() + 90 * 60 * 1000);
    const eh = endDate.getHours();
    const em = endDate.getMinutes();
    const endStr = `${String(eh).padStart(2, "0")}:${String(em).padStart(2, "0")}`;
    dispatchAction({ type: "add", day, start: startStr, end: endStr });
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

  // Main screen
  return (
    <SafeAreaView style={styles.container}>
      <ViewSwitch activeView={activeView} onViewChange={handleViewChange} />

      {activeView === "stundenplan" && (viewingPC || !!personalized) && (
        <View style={styles.pcBar}>
          {viewingPC ? (
            <>
              <Pressable style={styles.pcSecondary} onPress={handleResetPC}>
                <Text style={styles.pcSecondaryText}>
                  {t("untis.personalize.reset")}
                </Text>
              </Pressable>
              <Pressable style={styles.pcDanger} onPress={handleDeletePC}>
                <Text style={styles.pcDangerText}>
                  {t("untis.personalize.delete")}
                </Text>
              </Pressable>
              <Pressable style={styles.pcSecondary} onPress={handleLeavePC}>
                <Text style={styles.pcSecondaryText}>
                  {t("untis.personalize.leave")}
                </Text>
              </Pressable>
            </>
          ) : (
            <Pressable style={styles.pcPrimary} onPress={handleEnterPC}>
              <Text style={styles.pcPrimaryText} numberOfLines={1}>
                {`★ ${personalized!.name}`}
              </Text>
            </Pressable>
          )}
        </View>
      )}

      {activeView === "stundenplan" && (
        <TimetableView
          courseName={displayName}
          events={visibleEvents}
          loading={loading}
          pivotDate={pivotDate}
          calendarRef={calendarRef}
          onDateChanged={handleDateChanged}
          onChangeCourse={handleChangeCourse}
          onRefresh={handleRefresh}
          onPressEvent={handlePressEvent}
          onPressEmpty={handlePressEmpty}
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

      <TextPromptModal
        visible={pcNameModal}
        title={t("untis.personalize.name_title")}
        message={t("untis.personalize.name_message")}
        placeholder={t("untis.personalize.name_placeholder")}
        submitLabel={t("untis.personalize.save")}
        onCancel={handlePCNameCancel}
        onSubmit={handlePCNameSubmit}
      />

      <TextPromptModal
        visible={renameModal.visible}
        title={t("untis.personalize.rename_title")}
        message={t("untis.personalize.rename_message")}
        initialValue={renameModal.current}
        placeholder={t("untis.personalize.rename_placeholder")}
        submitLabel={t("untis.personalize.save")}
        onCancel={() =>
          setRenameModal({ visible: false, subjectId: 0, current: "" })
        }
        onSubmit={handleRenameSubmit}
      />

      <AddSubjectModal
        visible={addModal.visible}
        initialDay={addModal.day}
        initialStart={addModal.start}
        initialEnd={addModal.end}
        onCancel={() =>
          setAddModal({ ...addModal, visible: false })
        }
        onSubmit={handleAddSubmit}
      />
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
    pcBar: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "center",
      gap: 8,
      paddingHorizontal: 12,
      paddingTop: 6,
      paddingBottom: 2,
    },
    pcPrimary: {
      flex: 1,
      backgroundColor: colors.primary,
      borderRadius: 8,
      paddingVertical: 8,
      alignItems: "center",
    },
    pcPrimaryText: {
      color: "#fff",
      fontWeight: "700",
      fontSize: 14,
    },
    pcSecondary: {
      paddingHorizontal: 10,
      paddingVertical: 8,
      borderRadius: 8,
      borderWidth: 1,
      borderColor: colors.border,
      backgroundColor: colors.surface,
    },
    pcSecondaryText: {
      color: colors.text,
      fontWeight: "600",
      fontSize: 13,
    },
    pcDanger: {
      paddingHorizontal: 10,
      paddingVertical: 8,
      borderRadius: 8,
      backgroundColor: "#E57373",
    },
    pcDangerText: {
      color: "#fff",
      fontWeight: "700",
      fontSize: 13,
    },
  });

// Applies the PC overrides (hides + renames) and merges in the user's custom courses.
function buildPersonalizedEvents(
  rawEvents: any[],
  pc: PersonalizedCalendar,
  loadedWeeks: Set<string>,
  defaultColor: string,
): any[] {
  const hidden = new Set(pc.hiddenSubjectIds);
  const filtered = rawEvents
    .filter((e) => !e.subjectId || !hidden.has(e.subjectId))
    .map((e) => {
      const override = e.subjectId ? pc.renames[e.subjectId] : undefined;
      if (!override) return e;
      return { ...e, title: override, fullTitle: override };
    });
  const custom = generateCustomEvents(pc.customCourses, loadedWeeks, defaultColor);
  return [...filtered, ...custom];
}

// Builds weekly-recurring calendar events from the PC's custom courses.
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
