# Step 1: Activity Tracker implementation plan

**Goal:** an installable Activity Tracker with day, week and month views, repeating routines, reminders and backup, on Android phone, Android tablet and Windows.

**Spec:** `docs/superpowers/specs/2026-12-29-dear-day-design.md`, Module 1. Owner's choices: `docs/DECISIONS.md` sections 2 to 4.

**Architecture:** calculation rules in plain Dart (`lib/activity/rules/`), one Drift database (`lib/core/db/`), a store that is the only code touching the Activity tables (`lib/activity/store.dart`), and screens on top. Other modules will use `ActivityStore`, never the tables.

**Gate:** stop after the demo. Only the owner's acceptance ends Step 1.

## Rules every task follows

- Tests for rules come first. `flutter analyze` and `flutter test` pass before each commit.
- No internet permission, no Android cloud backup, no polling or background service.
- Touch targets at least 48 dp. Layouts survive 2x text size. Contrast at least 4.5 to 1.
- No personal data, private links or session IDs in code, tests or commit messages.

## Data

Dates are whole-day numbers. Times are minutes from midnight of the date the entry is anchored to, so 1 am after Tuesday night is Tuesday, minute 1500. This keeps real clock times unchanged when the owner edits the day periods.

| Table | Holds |
|---|---|
| `activities` | One-off activities: date, content, status, actual times |
| `routines` | Name and emoji |
| `routine_spans` | From, optional end, weekdays. Changing a schedule ends the old span yesterday and starts a new one today, so the past stays as it was |
| `routine_items` | Versions of each repeated activity. `series_id` links versions, with a valid-from and valid-to date |
| `item_days` | One series on one date: cancelled, changed fields only, status, actual times |
| `takeovers` | Which routine hides which other routine |
| `settings` | Period start times, last backup date |

All rows have a UUID and edit times. Content is name, emoji, colour, start, length, note and optional reminder lead time.

## Tasks

- [x] **1. Time rules** (`lib/core/day_time.dart`): `Day`, `DayParts`, period of a minute, logical day of a moment, time labels. Tests: the four switch times are each exact, midnight stays in Night, 1 am belongs to the day before, edited periods, invalid period order is refused.
- [x] **2. Occurrence rules** (`lib/activity/rules/`): what appears on a day, takeovers, overlaps, routine conflicts, summaries, reminder planning. Tests: weekdays and end dates, one-day changes, versions, takeover returns afterwards, a taken-over activity already marked done stays visible, no routine cycle can hide everything, sleep past midnight overlaps the next morning, reminder limit.
- [x] **3. Database and store:** schema, edit and delete with the three scopes, routine schedule changes, marks. Tests: each scope, hand-made changes survive an all-days edit, the past is unchanged by a schedule change, data survives closing and reopening.
- [x] **4. Backup:** one `.dearday` file. Import checks the file, warns, keeps a safety copy, then replaces everything in one transaction. Tests: B replaces A completely, the safety copy restores A, a broken or newer-version file changes nothing, cancelling changes nothing.
- [x] **5. Reminders:** planned by the rules, handed to the operating system, refreshed when the app opens or data changes. Only differences are sent.
- [x] **6. Theme and phone screens:** Look A, day, week and month, activity editor, routine editor, settings.
- [x] **7. Wide screens:** Look B on tablet and Windows, and a two-by-two version for an upright tablet.
- [x] **8. Screen tests** at phone, tablet and desktop sizes, at normal and 2x text.
- [x] **9. GitHub Actions:** tests, test APK, Windows build, and an emulator run that installs the app and checks saving and reminders.
- [ ] **10. Demo:** screenshots, private preview with sample data, test APK, device checklist. Stop.

## Cases most likely to hurt a person

1. A reminder fires for an activity that was cancelled, skipped or already done. It must not.
2. A routine change rewrites history. Past days must stay the same.
3. An import fails half way. The old data must still be there.
4. An activity ends after midnight or spans the Morning boundary. It stays on its own day.
5. Large text on a small phone hides a button. Everything must remain reachable.
