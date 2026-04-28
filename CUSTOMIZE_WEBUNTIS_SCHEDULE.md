# Customize WebUntis Schedule (Add, Remove, Rename, Reset)

Feature branch: `500-customize-webuntis-schedule`

## Goal

Let each user personalize the WebUntis timetable instead of being limited to
the default Studiengang-sorted class view:

1. **Hide** unwanted subjects so they no longer appear in the calendar.
2. **Rename** subjects to a label of the user's choice.
3. **Add** missing courses by typing them manually (title, day, time,
   optional location) — they show up as weekly recurring events.
4. **Rename the calendar itself** (custom name shown in the header instead
   of the Studiengang name).
5. **Reset** everything back to the untouched default WebUntis plan.

The user types custom courses directly; we do **not** merge in lessons from
other Studiengänge. This keeps the feature simple and avoids extra network
calls.

## Storage model

All customizations are stored in `AsyncStorage` under one key,
`webuntis_customization`, as a single JSON object:

```ts
{
  customName: string | null,
  hiddenSubjectIds: number[],
  renamedSubjects: { [subjectId: number]: string },
  customCourses: Array<{
    id: string,
    title: string,
    location?: string,
    dayOfWeek: number, // 1 = Mon ... 7 = Sun
    startTime: string, // "HH:MM"
    endTime: string,   // "HH:MM"
    color?: string,
  }>
}
```

## Render flow

1. `fetchTimetableForClass` pulls lessons from WebUntis (unchanged) and now
   tags each event with its `subjectId` and original `rawName`.
2. A `useMemo` builds `visibleEvents`:
   - drops events whose `subjectId` is in `hiddenSubjectIds`,
   - rewrites `title` / `fullTitle` if a rename override exists,
   - appends weekly-recurring events for each custom course across all
     `loadedWeeks`.
3. `TimetableView` receives `visibleEvents` and the header uses
   `customization.customName` if set, otherwise the default class name.

## Entry point

A gear button (⚙) next to the refresh (↻) button in the timetable header
opens the new **Customize** screen. The screen has four sections:

- calendar name (text input + save),
- subjects currently in the timetable (hide toggle + rename prompt),
- custom courses list + a small form to add new ones,
- reset button (with confirmation alert).

## Files touched

| File | Change |
|---|---|
| `src/utils/untis-storage.ts` | Appended `Customization` / `CustomCourse` types and `loadCustomization` / `saveCustomization` / `clearCustomization` / `defaultCustomization` helpers. |
| `src/components/untis/customization.tsx` | **New** — the Customize screen. |
| `src/components/untis/index.ts` | Appended export for the new component + type. |
| `src/components/untis/timetable-view.tsx` | Added optional `onCustomize` prop and a ⚙ button in the header. |
| `src/app/(tabs)/untis.tsx` | Loads customization on mount; tags events with `subjectId` + `rawName`; computes `visibleEvents` via `useMemo`; renders the Customize screen; uses custom calendar name; `generateCustomEvents` helper appended at the end. |
| `src/locales/en.json`, `src/locales/de.json` | Appended the `untis.customize.*` strings in both languages. |

## Acceptance criteria mapping

- **Add/Remove** — subjects get a hide/show toggle (remove from the view);
  users can add their own courses via a form.
- **Custom Calendar Naming** — `customName` field shown in the header when
  set.
- **Reset** — `clearCustomization()` wipes the stored object and reverts to
  the default plan.

## Known simplifications

- Rename uses `Alert.prompt`, which is iOS-only. On Android the prompt is a
  no-op; we can later replace it with a small custom modal if needed.
- Custom courses recur weekly forever (no start/end date range).
- Day-of-week is typed as a number (1–7). A picker UI could replace this
  later.
