import type { CourseInfo } from "@/components/untis/course-selection";
import { CourseSelection } from "@/components/untis/course-selection";
import { LoginForm } from "@/components/untis/login-form";
import type { AddSubjectPayload } from "@/components/untis/personalized-modals";
import {
  ActionSheetModal,
  AddSubjectModal,
  TextPromptModal,
} from "@/components/untis/personalized-modals";
import type { RoomInfo } from "@/components/untis/room-search";
import { BUILDINGS, RoomSearch } from "@/components/untis/room-search";
import {
  TimetableView,
  type CalendarEvent,
} from "@/components/untis/timetable-view";
import type { ActiveView } from "@/components/untis/view-switch";
import { ViewSwitch } from "@/components/untis/view-switch";
import { useWebUntisAuth } from "@/contexts/auth-context";
import { useAppTheme } from "@/contexts/theme-context";
import { WebUntisClient, type UntisLesson } from "@/services/webuntis-client";
import {
  formatDateToUntis,
  formatTimeToUntis,
  getMonday,
  parseUntisDateTime,
} from "@/utils/untis-helpers";
import type { CustomCourse, PersonalizedCalendar } from "@/utils/untis-storage";
import {
  clearCredentials,
  loadCoursePrefs,
  loadCredentials,
  loadPersonalizedList,
  loadStarredCourses,
  makePersonalized,
  saveCoursePrefs,
  saveCredentials,
  savePersonalizedList,
  saveStarredCourses,
} from "@/utils/untis-storage";
import type { CalendarKitHandle, OnEventResponse } from "@howljs/calendar-kit";
import React, {
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
} from "react";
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
] as const;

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

  // Personalized calendars — many can coexist; viewingPCId points to the active one.
  const [personalizedList, setPersonalizedList] = useState<
    PersonalizedCalendar[]
  >([]);
  const [viewingPCId, setViewingPCId] = useState<string | null>(null);
  // True while the user is in edit mode (hide/rename/add are allowed).
  const [editMode, setEditMode] = useState(false);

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
    firstMonday: Date; // Monday of the visible week when the modal opened
  }>({
    visible: false,
    day: 1,
    start: "08:00",
    end: "09:30",
    firstMonday: getMonday(new Date()),
  });
  const [renamePcModal, setRenamePcModal] = useState<{
    visible: boolean;
    pcId: string;
    current: string;
  }>({ visible: false, pcId: "", current: "" });
  const [moreMenuVisible, setMoreMenuVisible] = useState(false);

  // Tracks the last time an event tap was handled, used to suppress the
  // outer Tap gesture from also firing the Add modal on subject taps.
  const lastEventPressRef = useRef<number>(0);

  // Action queued while we ask the user to name their personalized calendar.
  type PendingAction =
    | { type: "hide"; subjectId: number }
    | { type: "rename"; subjectId: number; currentName: string }
    | {
        type: "add";
        day: number;
        start: string;
        end: string;
        firstMonday: Date;
      };
  const [pendingAction, setPendingAction] = useState<PendingAction | null>(
    null,
  );

  // Timetable state
  const [events, setEvents] = useState<
    (CalendarEvent & Record<string, unknown>)[]
  >([]);
  const [currentDate] = useState(new Date());
  const pivotDate = getMonday(currentDate);
  const calendarRef = useRef<CalendarKitHandle>(null);
  const [loadedWeeks, setLoadedWeeks] = useState<Set<string>>(new Set());

  // Subject color tracking (per component instance)
  const subjectColorMapRef = useRef(new Map<number, string>());
  const colorIndexRef = useRef(0);

  const getColorForSubject = useCallback((subjectId: number): string => {
    const map = subjectColorMapRef.current;
    if (!map.has(subjectId)) {
      map.set(
        subjectId,
        COURSE_COLORS[colorIndexRef.current % COURSE_COLORS.length] ??
          COURSE_COLORS[0],
      );
      colorIndexRef.current++;
    }
    return map.get(subjectId) ?? COURSE_COLORS[0];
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
      if (!isBackground) {
        setLoading(true);
      }

      try {
        const dateToUse = forDate ?? currentDate;
        const monday = getMonday(dateToUse);
        const endDate = new Date(monday);
        endDate.setDate(monday.getDate() + 6);

        const start = formatDateToUntis(monday);
        const end = formatDateToUntis(endDate);

        const weekKey = monday.toISOString().split("T")[0] ?? "";
        setLoadedWeeks((prev) => new Set([...prev, weekKey]));

        const lessons = await client.getTimetable(
          parseInt(courseId),
          start,
          end,
        );

        const newEvents = lessons.map(
          (lesson: UntisLesson & Record<string, unknown>, index) => {
            const sTime = parseUntisDateTime(lesson.date, lesson.startTime);
            const eTime = parseUntisDateTime(lesson.date, lesson.endTime);

            let title = "Unknown";
            let fullTitle = "Unknown";
            let subjectId = 0;
            if (lesson.su.length > 0) {
              const su = lesson.su[0];
              title = su?.name || "Subject";
              fullTitle = su?.longName || su?.name || "Subject";
              subjectId = su?.id ?? 0;
            }

            let location = "";
            if (lesson.ro.length > 0) {
              location = lesson.ro
                .map((r) => r.name || "")
                .filter(Boolean)
                .join(", ");
            }

            const activityType =
              typeof lesson.activityType === "string"
                ? lesson.activityType
                : "";

            const eventId = lesson.id
              ? `lesson-${lesson.id}`
              : `${lesson.date}-${lesson.startTime}-${lesson.endTime}-${lesson.su[0]?.id ?? "x"}-${lesson.ro[0]?.id ?? "x"}-${index}`;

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
          },
        );

        setEvents((prev) => {
          const existingIds = new Set(prev.map((e) => e.id));
          const uniqueNewEvents = newEvents.filter(
            (e) => !existingIds.has(e.id),
          );
          return [...prev, ...uniqueNewEvents];
        });
      } catch (e: unknown) {
        if (!isBackground) {
          Alert.alert(t("errors.fetch_failed"), (e as Error).message);
        } else {
          console.error("Background fetch failed:", (e as Error).message);
        }
      } finally {
        if (!isBackground) {
          setLoading(false);
        }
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
            void fetchTimetableForClass(coursePrefs.classId);
          }
        } catch (loginError) {
          console.error("Auto-login failed:", loginError);
        }
      }

      const starred = await loadStarredCourses();
      setStarredCourseIds(starred);

      const list = await loadPersonalizedList();
      setPersonalizedList(list);
    } catch (e) {
      console.error("Failed to load saved data:", e);
    } finally {
      setInitialLoading(false);
    }
  }, [client, fetchTimetableForClass]);

  // Load saved data on mount
  useEffect(() => {
    const timeout = setTimeout(() => {
      void loadSavedData();
    }, 0);
    return () => clearTimeout(timeout);
  }, [loadSavedData]);

  const resetState = useCallback(() => {
    setUsername("");
    setPassword("");
    setSaveCredentialsEnabled(false);
    setIsLoggedIn(false);
    setEvents([]);
    setClassId(null);
    setSelectedCourseName("");
    setShowCourseSelection(false);
    setViewingPCId(null);
    setPersonalizedList([]);
  }, []);

  // Handle logout from settings
  useEffect(() => {
    if (logoutTrigger > 0) {
      const timeout = setTimeout(() => {
        resetState();
      }, 0);
      return () => clearTimeout(timeout);
    }
  }, [logoutTrigger, resetState]);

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
        void fetchTimetableForClass(classId);
      } else {
        void fetchAvailableCourses();
      }
    } catch (e: unknown) {
      Alert.alert(t("untis.login.login_failed_title"), (e as Error).message);
    } finally {
      setLoading(false);
    }
  };

  const fetchAvailableCourses = async () => {
    setLoading(true);
    try {
      const classes = await client.getClasses();
      const courses: CourseInfo[] = classes.map((c) => ({
        id: c.id,
        name: c.name,
        longName: c.longName || c.name,
      }));
      courses.sort((a, b) => a.name.localeCompare(b.name));
      setAvailableCourses(courses);
      setShowCourseSelection(true);
    } catch (e: unknown) {
      Alert.alert(t("errors.failed_to_load_courses"), (e as Error).message);
    } finally {
      setLoading(false);
    }
  };

  const selectCourse = async (course: CourseInfo) => {
    setClassId(course.id.toString());
    setSelectedCourseName(course.name);
    setShowCourseSelection(false);
    setViewingPCId(null);
    setEditMode(false);
    setEvents([]);
    setLoadedWeeks(new Set());
    resetSubjectColors();

    await Promise.all([
      saveCoursePrefs(course.id.toString(), course.name),
      fetchTimetableForClass(course.id.toString()),
    ]);
  };

  const handleDateChanged = useCallback(
    (date: string) => {
      const newDate = new Date(date);
      const monday = getMonday(newDate);
      const weekKey = monday.toISOString().split("T")[0];

      if (weekKey && !loadedWeeks.has(weekKey) && classId && isLoggedIn) {
        setLoadedWeeks((prev) => new Set([...prev, weekKey]));
        void fetchTimetableForClass(classId, monday, true);
      }
    },
    [loadedWeeks, classId, isLoggedIn, fetchTimetableForClass],
  );

  const handleRefresh = () => {
    setLoadedWeeks(new Set());
    setEvents([]);
    if (classId) {
      void fetchTimetableForClass(classId);
    }
  };

  const handleChangeCourse = () => {
    setShowCourseSelection(true);
    void fetchAvailableCourses();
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
    } catch (e: unknown) {
      Alert.alert(
        t("errors.search_failed"),
        e instanceof Error ? e.message : String(e),
      );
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

  // The PC currently being viewed (or null when the user is on a regular course).
  const personalized = useMemo(
    () =>
      viewingPCId
        ? (personalizedList.find((p) => p.id === viewingPCId) ?? null)
        : null,
    [viewingPCId, personalizedList],
  );

  // Events passed to the calendar — overrides apply ONLY in the personalized view.
  const visibleEvents = useMemo(() => {
    if (!personalized) {
      return events as CalendarEvent[]; // No overrides when not in a PC
    }
    return buildPersonalizedEvents(events, personalized, colors.primary);
  }, [events, personalized, colors.primary]);

  // Header label: PC name when viewing one, otherwise the regular course name.
  const displayName = personalized ? personalized.name : selectedCourseName;

  // Switches the timetable into a personalized calendar (refetches if base differs).
  const handleEnterPC = (pcId: string) => {
    const target = personalizedList.find((p) => p.id === pcId);
    if (!target) {
      return;
    }
    if (classId !== target.baseClassId) {
      setClassId(target.baseClassId);
      setSelectedCourseName(target.baseClassName);
      setEvents([]);
      setLoadedWeeks(new Set());
      resetSubjectColors();
      void fetchTimetableForClass(target.baseClassId);
    }
    setViewingPCId(target.id);
    setEditMode(false);
  };

  // Replaces a PC in the list (in-memory) and persists the whole list.
  const upsertPc = useCallback(
    (next: PersonalizedCalendar) => {
      const list = personalizedList.some((p) => p.id === next.id)
        ? personalizedList.map((p) => (p.id === next.id ? next : p))
        : [...personalizedList, next];
      setPersonalizedList(list);
      void savePersonalizedList(list);
    },
    [personalizedList],
  );

  // Wipes hides/renames/custom courses for the active PC, keeping its name.
  const handleResetPC = () => {
    if (!personalized) {
      return;
    }
    Alert.alert(
      t("untis.personalize.reset_title"),
      t("untis.personalize.reset_message"),
      [
        { text: t("untis.personalize.cancel"), style: "cancel" },
        {
          text: t("untis.personalize.reset"),
          style: "destructive",
          onPress: () => {
            const fresh: PersonalizedCalendar = {
              ...personalized,
              hiddenSubjectIds: [],
              renames: {},
              customCourses: [],
            };
            upsertPc(fresh);
          },
        },
      ],
    );
  };

  // Deletes the active PC entirely and falls back to the underlying base course view.
  const handleDeletePC = () => {
    if (!personalized) {
      return;
    }
    Alert.alert(
      t("untis.personalize.delete_title"),
      t("untis.personalize.delete_message"),
      [
        { text: t("untis.personalize.cancel"), style: "cancel" },
        {
          text: t("untis.personalize.delete"),
          style: "destructive",
          onPress: () => {
            const list = personalizedList.filter(
              (p) => p.id !== personalized.id,
            );
            setPersonalizedList(list);
            void savePersonalizedList(list);
            setViewingPCId(null);
          },
        },
      ],
    );
  };

  // Applies a hide/rename/add action against the given PC (in-memory + persisted).
  const runAction = useCallback(
    (action: PendingAction, pc: PersonalizedCalendar) => {
      if (action.type === "hide") {
        const next: PersonalizedCalendar = {
          ...pc,
          hiddenSubjectIds: Array.from(
            new Set([...pc.hiddenSubjectIds, action.subjectId]),
          ),
        };
        upsertPc(next);
      } else if (action.type === "rename") {
        setRenameModal({
          visible: true,
          subjectId: action.subjectId,
          current: action.currentName,
        });
      } else {
        setAddModal({
          visible: true,
          day: action.day,
          start: action.start,
          end: action.end,
          firstMonday: action.firstMonday,
        });
      }
    },
    [upsertPc],
  );

  // Runs the queued action immediately when in a PC, otherwise asks for a name first.
  const dispatchAction = useCallback(
    (action: PendingAction) => {
      if (!classId) {
        return;
      }
      if (!personalized) {
        setPendingAction(action);
        setPcNameModal(true);
        return;
      }
      runAction(action, personalized);
    },
    [classId, personalized, runAction],
  );

  // Creates a brand-new PC under the user-supplied name, then runs the queued action.
  const handlePCNameSubmit = async (rawName: string) => {
    const name = rawName.trim() || t("untis.personalize.default_name");
    if (!classId) {
      setPcNameModal(false);
      return;
    }
    const created = makePersonalized(name, classId, selectedCourseName);
    const list = [...personalizedList, created];
    setPersonalizedList(list);
    await savePersonalizedList(list);
    setPcNameModal(false);
    setViewingPCId(created.id);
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

  // Persists the rename for a subject inside the active PC.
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
    upsertPc({ ...personalized, renames });
    setRenameModal({ visible: false, subjectId: 0, current: "" });
  };

  // Adds the user-typed subject to the active PC's custom courses.
  const handleAddSubmit = (payload: AddSubjectPayload) => {
    if (!personalized) {
      setAddModal({ ...addModal, visible: false });
      return;
    }
    // Anchor the recurrence to the Monday of the first occurrence's week.
    const firstOccurrence = mondayPlusDay(
      addModal.firstMonday,
      payload.dayOfWeek,
    );
    const course: CustomCourse = {
      id: `cc-${Date.now()}-${Math.floor(Math.random() * 10000)}`,
      title: payload.title,
      location: payload.location,
      dayOfWeek: payload.dayOfWeek as CustomCourse["dayOfWeek"],
      startTime: payload.startTime as CustomCourse["startTime"],
      endTime: payload.endTime as CustomCourse["endTime"],
      weekInterval: payload.weekInterval,
      firstDate: firstOccurrence.toISOString(),
    };
    upsertPc({
      ...personalized,
      customCourses: [...personalized.customCourses, course],
    });
    setAddModal({ ...addModal, visible: false });
  };

  // Removes a custom course (id like "custom-<ccId>-<weekKey>") from the active PC.
  const removeCustomCourse = useCallback(
    (eventId: string) => {
      if (!personalized) {
        return;
      }
      const match = /^custom-(cc-\d+-\d+)-/.exec(eventId);
      const ccId = match ? match[1] : null;
      if (!ccId) {
        return;
      }
      upsertPc({
        ...personalized,
        customCourses: personalized.customCourses.filter((c) => c.id !== ccId),
      });
    },
    [personalized, upsertPc],
  );

  // Shows the subject popup. In edit mode it offers Delete/Rename (or Remove
  // for a custom subject); otherwise it's a read-only details view.
  const handlePressEvent = useCallback(
    (event: OnEventResponse) => {
      lastEventPressRef.current = Date.now();
      const startDate = new Date(event.start.dateTime ?? "");
      const endDate = new Date(event.end.dateTime ?? "");
      const start = startDate.toLocaleTimeString([], {
        hour: "2-digit",
        minute: "2-digit",
      });
      const end = endDate.toLocaleTimeString([], {
        hour: "2-digit",
        minute: "2-digit",
      });
      const lines: string[] = [`🕐 ${start} - ${end}`];
      if (event.location) {
        lines.push(`📍 ${event.location}`);
      }
      const title = event.fullTitle || event.title || "";

      const isCustom = event.activityType === "custom";
      const subjectId = event.subjectId as number | undefined;

      // Read-only view when not in edit mode — just info + close.
      if (!editMode) {
        Alert.alert(title, lines.join("\n"));
        return;
      }

      if (isCustom && personalized) {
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

      if (subjectId) {
        const abbreviation = (event.rawName as string) || event.title || "";
        const currentName = personalized?.renames[subjectId] ?? abbreviation;
        Alert.alert(title, lines.join("\n"), [
          { text: t("untis.personalize.close"), style: "cancel" },
          {
            text: t("untis.personalize.hide"),
            style: "destructive",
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
    },
    [editMode, personalized, t, removeCustomCourse, dispatchAction],
  );

  // Opens the Add modal pre-filled from the empty slot the user tapped (1.5h default).
  // Only fires in edit mode; suppressed for ~250ms after a subject tap.
  const handlePressEmpty = (date: Date) => {
    if (!editMode) {
      return;
    }
    if (Date.now() - lastEventPressRef.current < 250) {
      return;
    }
    const slot = slotFromDate(date);
    dispatchAction({
      type: "add",
      ...slot,
      firstMonday: getMonday(date),
    });
  };

  // Opens the action-sheet modal with calendar-level actions (rename / reset / delete).
  const handleShowMore = () => {
    if (!personalized) {
      return;
    }
    setMoreMenuVisible(true);
  };

  // Toggles edit mode; on entering, shows a short explainer so the user knows
  // they can now rename, delete or add subjects.
  const handleToggleEdit = () => {
    if (editMode) {
      setEditMode(false);
      return;
    }
    Alert.alert(
      t("untis.personalize.edit_alert_title"),
      t("untis.personalize.edit_alert_message"),
      [{ text: "OK", onPress: () => setEditMode(true) }],
    );
  };

  // Opens the rename-PC modal for the entry the user tapped in the list.
  const handleStartRenamePc = (pcId: string) => {
    const target = personalizedList.find((p) => p.id === pcId);
    if (!target) {
      return;
    }
    setRenamePcModal({ visible: true, pcId, current: target.name });
  };

  // Persists the new name for the selected PC.
  const handleRenamePcSubmit = (rawValue: string) => {
    const trimmed = rawValue.trim();
    const target = personalizedList.find((p) => p.id === renamePcModal.pcId);
    if (!target || trimmed === "") {
      setRenamePcModal({ visible: false, pcId: "", current: "" });
      return;
    }
    upsertPc({ ...target, name: trimmed });
    setRenamePcModal({ visible: false, pcId: "", current: "" });
  };

  const styles = createStyles(colors);

  // Loading state
  if (initialLoading) {
    return (
      <SafeAreaView style={styles.container} edges={["top"]}>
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

  // Course selection screen — pure list now; rename happens via the More menu.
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
        personalizedList={personalizedList.map((p) => ({
          id: p.id,
          name: p.name,
          baseClassName: p.baseClassName,
        }))}
        onSelectPersonalized={(pcId) => {
          setShowCourseSelection(false);
          handleEnterPC(pcId);
        }}
      />
    );
  }

  // Main screen
  return (
    <SafeAreaView style={styles.container} edges={["top"]}>
      <ViewSwitch activeView={activeView} onViewChange={handleViewChange} />

      {activeView === "stundenplan" && (
        <TimetableView
          courseName={displayName}
          events={visibleEvents}
          loading={loading}
          pivotDate={pivotDate}
          calendarRef={calendarRef as React.RefObject<CalendarKitHandle>}
          onDateChanged={handleDateChanged}
          onChangeCourse={handleChangeCourse}
          onRefresh={handleRefresh}
          onPressEvent={handlePressEvent}
          onPressEmpty={handlePressEmpty}
          onMorePC={personalized ? handleShowMore : undefined}
          onToggleEdit={handleToggleEdit}
          editing={editMode}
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
        onCancel={() => setAddModal({ ...addModal, visible: false })}
        onSubmit={handleAddSubmit}
      />

      <TextPromptModal
        visible={renamePcModal.visible}
        title={t("untis.personalize.rename_pc_title")}
        initialValue={renamePcModal.current}
        placeholder={t("untis.personalize.rename_pc_placeholder")}
        submitLabel={t("untis.personalize.save")}
        onCancel={() =>
          setRenamePcModal({ visible: false, pcId: "", current: "" })
        }
        onSubmit={handleRenamePcSubmit}
      />

      <ActionSheetModal
        visible={moreMenuVisible}
        title={personalized?.name}
        cancelLabel={t("untis.personalize.cancel")}
        onCancel={() => setMoreMenuVisible(false)}
        actions={
          personalized
            ? [
                {
                  label: t("untis.personalize.rename"),
                  onPress: () => handleStartRenamePc(personalized.id),
                },
                {
                  label: t("untis.personalize.reset"),
                  onPress: handleResetPC,
                },
                {
                  label: t("untis.personalize.delete"),
                  destructive: true,
                  onPress: handleDeletePC,
                },
              ]
            : []
        }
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
  });

// Applies the PC overrides (hides + renames) and merges in the user's custom courses.
function buildPersonalizedEvents(
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  rawEvents: any[],
  pc: PersonalizedCalendar,
  defaultColor: string,
): CalendarEvent[] {
  const hidden = new Set(pc.hiddenSubjectIds);
  const filtered = rawEvents
    .filter((e) => !e.subjectId || !hidden.has(e.subjectId))
    .map((e) => {
      const override = e.subjectId ? pc.renames[e.subjectId] : undefined;
      if (!override) {
        return e;
      }
      return { ...e, title: override, fullTitle: override };
    });
  const custom = generateCustomEvents(pc.customCourses, defaultColor);
  return [...filtered, ...custom];
}

// Returns a date at the given day-of-week (1..7) within the given Monday's week.
function mondayPlusDay(monday: Date, dayOfWeek: number): Date {
  const d = new Date(monday);
  d.setDate(monday.getDate() + (dayOfWeek - 1));
  d.setHours(0, 0, 0, 0);
  return d;
}

// True when the given week's Monday is on the recurrence cycle of the course.
function weekMatchesRecurrence(weekMonday: Date, c: CustomCourse): boolean {
  const interval = c.weekInterval && c.weekInterval > 0 ? c.weekInterval : 1;
  if (interval === 1) {
    return true;
  }
  if (!c.firstDate) {
    return true;
  }
  const first = new Date(c.firstDate);
  if (isNaN(first.getTime())) {
    return true;
  }
  const firstMonday = new Date(first);
  const dayShift = (first.getDay() + 6) % 7; // 0 = Monday
  firstMonday.setDate(first.getDate() - dayShift);
  firstMonday.setHours(0, 0, 0, 0);
  const msPerWeek = 7 * 24 * 60 * 60 * 1000;
  const diffWeeks = Math.round(
    (weekMonday.getTime() - firstMonday.getTime()) / msPerWeek,
  );
  return diffWeeks >= 0 && diffWeeks % interval === 0;
}

// Builds recurring calendar events for a wide window around today (decoupled from
// WebUntis fetches, so custom subjects appear in every visible week).
function generateCustomEvents(
  customCourses: CustomCourse[],
  defaultColor: string,
): CalendarEvent[] {
  if (customCourses.length === 0) {
    return [];
  }
  const WEEKS_BACK = 8;
  const WEEKS_FORWARD = 40;
  const today = new Date();
  const centerMonday = new Date(today);
  centerMonday.setDate(today.getDate() - ((today.getDay() + 6) % 7));
  centerMonday.setHours(0, 0, 0, 0);

  const out: CalendarEvent[] = [];
  for (let w = -WEEKS_BACK; w <= WEEKS_FORWARD; w++) {
    const monday = new Date(centerMonday);
    monday.setDate(centerMonday.getDate() + w * 7);
    const weekKey = monday.toISOString().split("T")[0];
    for (const c of customCourses) {
      if (!weekMatchesRecurrence(monday, c)) {
        continue;
      }
      const date = new Date(monday);
      date.setDate(monday.getDate() + (c.dayOfWeek - 1));
      const [sh, sm] = c.startTime.split(":").map((n) => parseInt(n, 10));
      const [eh, em] = c.endTime.split(":").map((n) => parseInt(n, 10));
      if ([sh, sm, eh, em].some((v) => v !== undefined && isNaN(v))) {
        continue;
      }
      const start = new Date(date);
      start.setHours(sh ?? 0, sm ?? 0, 0, 0);
      const end = new Date(date);
      end.setHours(eh ?? 0, em ?? 0, 0, 0);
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

// Extracts day-of-week (1..7, Mon=1) and HH:MM start/end (+1.5h) from a date.
function slotFromDate(date: Date): { day: number; start: string; end: string } {
  const jsDay = date.getDay(); // 0 = Sunday
  const day = jsDay === 0 ? 7 : jsDay;
  const pad = (n: number) => String(n).padStart(2, "0");
  const start = `${pad(date.getHours())}:${pad(date.getMinutes())}`;
  const endDate = new Date(date.getTime() + 90 * 60 * 1000);
  const end = `${pad(endDate.getHours())}:${pad(endDate.getMinutes())}`;
  return { day, start, end };
}
