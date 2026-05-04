# Personalized WebUntis Calendar (v2)

Feature branch: `500-customize-webuntis-schedule`

## What changed vs. v1

The first version stored hides/renames/custom courses on the **course itself**,
which meant a custom subject added in one course showed up in **every** course
view (the bug). The Customize page was also a separate screen, which made the
flow heavier than it needed to be.

The new model keeps the original course untouched and saves all customizations
into a single, separate **personalized calendar (PC)**. There is at most one PC
at a time. Browsing other courses still works as before — the PC just sits
alongside them and is selectable from a button above the timetable.

## Goal

1. Tap a subject → popup with **Hide** / **Rename**.
2. Tap an empty slot in the calendar → **Add a subject** (day + start time
   pre-filled from the tap, default duration **1.5 h**).
3. The first hide/rename/add asks for a **name** for the PC. From then on, all
   edits go into that PC, and the original course is left untouched.
4. A small bar above the calendar shows the PC entry, plus **Reset** (wipe
   overrides, keep the name) and **Delete** (remove the PC entirely).

## Storage model

`AsyncStorage` key `webuntis_personalized_calendar`, single object (or `null`):

```ts
{
  name: string,
  baseClassId: string,
  baseClassName: string,
  hiddenSubjectIds: number[],
  renames: { [subjectId: number]: string },
  customCourses: Array<{
    id: string,
    title: string,
    location?: string,
    dayOfWeek: number,  // 1 = Mon ... 7 = Sun
    startTime: string,  // "HH:MM"
    endTime: string,
    color?: string,
  }>
}
```

## Render flow

`fetchTimetableForClass` is unchanged — it returns events tagged with
`subjectId` and `rawName`.

`visibleEvents` is computed conditionally:

- Not viewing the PC → return raw events. **No overrides leak in.** This is
  the bug fix.
- Viewing the PC → `buildPersonalizedEvents` removes hidden subjects, rewrites
  titles for renamed subjects, and appends the user's custom courses across
  every loaded week.

## Where edit actions are allowed

- Inside the **PC** view → always.
- Inside a **regular** course view → only when **no PC exists yet**. The first
  edit prompts for a name and creates the PC based on the current course.
- Inside a regular course while a PC already exists → no edit buttons (single
  PC at a time, no conflicts).

This is captured by `canEdit = viewingPC || !personalized`.

## Top bar (above the calendar)

| State | What's shown |
|---|---|
| No PC, regular course | (bar hidden) |
| PC exists, regular course | `★ <PC name>` button — tap to switch to the PC |
| Viewing the PC | `Reset` · `Delete` · `Show course` (back to base course raw view) |

## Files

| File | Change |
|---|---|
| `src/utils/untis-storage.ts` | Removed the v1 `Customization` block. Appended new types `PersonalizedCalendar`/`CustomCourse` and helpers `loadPersonalized`, `savePersonalized`, `resetPersonalized`, `deletePersonalized`, `makePersonalized`. |
| `src/components/untis/personalized-modals.tsx` | **New** — cross-platform modals: `TextPromptModal` (used for naming the PC and renaming a subject) and `AddSubjectModal` (form with day picker and time inputs). Replaces the iOS-only `Alert.prompt`. |
| `src/components/untis/timetable-view.tsx` | Dropped the ⚙ button (no separate screen anymore). Added two pass-through props: `onPressEvent` (so the parent can show a custom popup with Hide/Rename) and `onPressEmpty` (parent decides what to do with empty-slot taps). |
| `src/components/untis/customization.tsx` | **Deleted** — replaced by inline interactions. |
| `src/components/untis/index.ts` | Dropped `CustomizationScreen`/`SubjectEntry`; added the modal exports. |
| `src/app/(tabs)/untis.tsx` | Replaced the v1 customization state with PC state + modal state + `pendingAction`. Subject popup, empty-slot tap, Reset and Delete handlers were appended **at the bottom of the component**. The render-flow helper at the end of the file now exposes `buildPersonalizedEvents` (overrides + custom events in one place); `generateCustomEvents` is kept as a small helper underneath. |
| `src/locales/en.json`, `src/locales/de.json` | Replaced the `untis.customize.*` block with `untis.personalize.*` (full set of strings for the new modals, popup buttons and confirms). |

## Code style

- One-line comment before each function explaining its purpose.
- New helpers appended at the end of files. Inline edits kept tight (a few
  lines each, mostly to remove the v1 hooks).
- Cross-platform modals — Android works.

## Known simplifications

- The Add modal uses two text inputs for start/end time (HH:MM). A native time
  picker could replace these later if desired.
- Custom courses still recur weekly forever (no end-date for the recurrence).
- Renaming the PC itself is done by deleting and recreating it on first edit.
  A dedicated "rename calendar" action can be added later if it's missed.
