# Personalized WebUntis Calendar (v3)

Feature branch: `500-customize-webuntis-schedule`

## Versioning notes

- **v1** stored hides/renames/custom courses on the course itself, so a custom
  subject leaked into every other course view. The UI was a separate Customize
  page.
- **v2** introduced a single "personalized calendar" (PC) stored separately
  from any course, with inline subject popups (Hide / Rename) and tap-empty to
  add. Limited to one PC at a time.
- **v3** (this version):
  - **Multiple personalized calendars.** A user can save many PCs based on the
    same or different courses.
  - **Tap on an empty slot to add a subject** (iPhone Calendar style). No
    explicit "+" button.
  - **Reset button on the right corner** of the timetable header, in a
    distinct orange color so it can't be confused with refresh.
  - **No more single-PC gating.** Editing a regular course always offers to
    save a new PC (the name prompt appears every time, even if other PCs
    already exist).

## Goal

1. Tap a subject → popup with **Hide** / **Rename**.
2. Tap an empty slot → **Add a subject** (day + start time pre-filled, default
   duration 1.5 h).
3. Tap "Save" with a name when prompted → a personalized calendar is created
   based on the current course; the original course stays untouched.
4. The personalized calendars show up in the **course selection screen**, in a
   "My Personalized Calendars" section above Favorites and All Courses.
5. While viewing a personalized calendar, the header shows
   `↻ refresh · 🗑 delete · Reset` (Reset is on the right, in orange).

## Storage model

`AsyncStorage` key `webuntis_personalized_calendars` — an array of:

```ts
{
  id: string,                  // stable unique id
  name: string,
  baseClassId: string,
  baseClassName: string,
  hiddenSubjectIds: number[],
  renames: { [subjectId: number]: string },
  customCourses: Array<{
    id: string,
    title: string,
    location?: string,
    dayOfWeek: number,         // 1 = Mon ... 7 = Sun
    startTime: string,         // "HH:MM"
    endTime: string,
    color?: string,
  }>
}
```

A one-time migration converts the legacy single-object key
(`webuntis_personalized_calendar`) into the new array on first load.

## Render flow

`fetchTimetableForClass` is unchanged — events are tagged with `subjectId` and
`rawName`.

`visibleEvents` is derived by `useMemo`:

- Not viewing a PC → return raw events. **No PC overrides leak into regular
  course views.**
- Viewing a PC → `buildPersonalizedEvents` removes hidden subjects, rewrites
  titles for renamed subjects, and appends the PC's custom courses across
  every loaded week.

## Edit flow

`canEdit` was removed — edits are always allowed.

- Editing a subject (or empty slot) **inside a PC** → applied to that PC.
- Editing a subject (or empty slot) **inside a regular course** → opens the
  "Save a personalized calendar" modal. On save, a fresh PC is created and
  the queued action is applied.
- The user can repeat this from any course to build several PCs.

## Top-bar layout

Header above the calendar (single row, same look as before):

| State | Buttons (left → right) |
|---|---|
| Regular course | `[course-name]` `[↻]` |
| Personalized view | `[course-name]` `[↻]` `[🗑]` `[Reset]` (Reset = orange, label, rightmost) |

Switching between courses / PCs is done by tapping the course name to open
the **course selection** screen, where a "My Personalized Calendars" section
lists all saved PCs at the top.

## Files

| File | Change |
|---|---|
| `src/utils/untis-storage.ts` | Replaced single-PC helpers with `loadPersonalizedList` / `savePersonalizedList` (array-based) and `makePersonalized` (now generates an `id`). Added a one-time legacy migration. |
| `src/components/untis/course-selection.tsx` | New `personalizedList` + `onSelectPersonalized(id)` props; renders a list of PC entries above Favorites and All Courses (each shows `★ <name>` + base course as subtitle). |
| `src/components/untis/timetable-view.tsx` | Dropped the `+` (`onAddPC`) prop and button. Reordered header buttons so **Reset** is rightmost, with an orange background and a text label to distinguish it from the refresh icon. |
| `src/app/(tabs)/untis.tsx` | State refactored: `personalizedList` + `viewingPCId` (with derived `personalized = list.find(viewingPCId)`). `canEdit` removed (always editable). `dispatchAction` always opens the name modal in a regular course; `handlePCNameSubmit` appends a new PC instead of replacing. New `upsertPc` helper. `handleAddPC` removed. |
| `src/components/untis/personalized-modals.tsx` | Unchanged. |
| `src/locales/en.json` / `de.json` | Existing `untis.personalize.*` keys reused. |

## Calendar-kit ⇄ Reanimated 4 note

The codebase uses `@howljs/calendar-kit ^2.5.6` together with
`react-native-reanimated ~4.1.1`. The library logs
`[Reanimated] You can not use setGestureState in non-worklet function` —
this is a known compatibility gap. Background taps (`onPressBackground`)
*should* fire; `onLongPressBackground` is also wired as a backup. If empty-
slot tap stops working in a future runtime, either:

- Pin reanimated to `^3.x`, or
- Upgrade calendar-kit to a version that targets reanimated 4.

## Known simplifications

- The Add modal still uses two text inputs for start/end (HH:MM); a native
  time picker can replace them later.
- Custom courses recur weekly forever; no end-date.
- A PC can only be deleted (not renamed) once saved — renaming the PC itself
  is not yet exposed.
