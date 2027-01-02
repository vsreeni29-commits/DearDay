# Step 7: connecting the parts, testing everything again, preparing the release

**Goal:** The six parts work as one app, everything is tested again, and a release needs only the owner's yes.

**Architecture:** Parts still never read each other's tables. The app layer (`lib/app/`) puts them together: `agenda.dart` shows the tasks of Time among the activities, `links.dart` leads from an activity to Reflect and Food. Nothing new is stored, so the database stays at version 9 and every older backup opens as before.

**Spec:** the design document, "Final step: connecting the modules", and `docs/DECISIONS.md` section 4l.

## What the owner chose

Tasks stand in Activity by themselves and count. Food logged from a meal ticks the meal as done, with "Undo". The key is made here and stored by the owner. Work is saved to the branch without asking each time. A release is asked for separately.

## Rules

**Tasks in Activity**

- A task stands on its own day, at the time the Time page gives it. It is worked out the same way (`layOut` with the day's activities), so both pages always agree.
- A task that does not fit its day has no time. It stays on the Time page only and does not count.
- It counts as planned with its estimate, and as done with the time it really took, or else its estimate.
- It has no "skipped" and no reminder, as in Step 2. Planning in Time still works around activities only, never around its own tasks.
- A small hourglass stands in front of its time. Ticking it is the tick of Time. Pressing it opens Time's own sheet.
- Its line says its time, and when it was really timed also that: "9:00 to 10:00 am, took 50 min".
- A new activity is offered a free time that no task has.
- On a phone, another day opens at the part with its first activity or task.

**Writing about an activity or a task**

- "Write about it" in the sheet of an activity or a task, once it has begun. It opens a page with its time, the real one if it was entered.
- When something was written about exactly that time, the button says "Read what you wrote" and opens it.
- An empty page that is closed again leaves nothing behind, as everywhere in Reflect.

**Food from a meal**

- "Log food" in the sheet of an activity that is a meal by its words (breakfast, lunch, dinner, snack, tiffin, tea and so on), or by its emoji when no word says otherwise. Cooking, buying and planning a meal are not meals. Not on a day that is still to come.
- The food gets the meal's start, or now when the meal is eaten earlier than planned.
- The first food ticks the meal. Taking all of it back again in the same window takes the tick away. A meal that was done before stays as it is. After closing, a message says so, with "Undo" for the tick. The food stays.

**Release**

- Version 1.0.0, build 1. The app, `pubspec.yaml` and the name of the release must agree, checked by a test and by the workflow.
- A tag such as `v1.0.0` starts the whole workflow. Only when every check passed, its last job puts the signed APK and the Windows folder as a ZIP on the releases page. Without a tag nothing is released. A tag is only made after the owner's yes.
- The key reaches the workflow from two secrets that only a tag's run reads: `DEAR_DAY_KEY_FILE` (the key as text) and `DEAR_DAY_KEY_PASSWORD`. The public fingerprint of the key stands in `android/key-fingerprint.txt`, so an app signed by another key is never released.
- On every other run the app is also built under its real name with a key that is thrown away, and the emulator moves the entries of "Dear Day Test" into it with a backup.

## Review focus

1. A task past midnight, before the next morning: it stays on its own day, in Night.
2. A finished task whose place was cut short: no false "Overlaps", no "9:00 to 9:00 am".
3. Mornings moved in Settings after the tasks were planned: each task still shows once.
4. A page that is built anew while a link's window is open (tablet turned, keyboard): nothing is lost.
5. Two quick presses on "Write about it" or "Log food": one page opens.

## Tasks

- [x] **1. Tasks among the activities** (`lib/activity/rules/model.dart`, `lib/activity/rules/agenda.dart`, `lib/time/store.dart`, `lib/app/agenda.dart`): `Occurrence` can be a task (`taskId`, `estimate`), `Agenda(schedule, tasks)` with `on`, `between`, `parts`, `TimeStore.watchDays(first, last)`, `agendaProvider(range)` and `shownAgenda`. Tests: same times as `dayPlan`, unplaced ones left out, past midnight, held ones, other mornings, counts and minutes, 300 random days where both pages agree.
- [x] **2. Activity's pages show them** (`tiles.dart`, `part_column.dart`, `day_phone.dart`, `week.dart`, `month.dart`, `activity_home.dart`, `activity_editor.dart`, `state.dart`). Tests: day, week and month on phone and tablet, ticked and moved on both pages, suns, free time for a new activity, all tested sizes with double text, contrast in four skies.
- [x] **3. Writing about it** (`lib/app/links.dart`, `activity_sheet.dart`, `task_sheet.dart`). Tests: time of the page, real time, not before it began, the page that is there already, two presses, turned tablet.
- [x] **4. Food from a meal** (`lib/food/rules/meals.dart`, `links.dart`). Tests: words and emoji, its time, tick and undo, taken back, was done already, a later day, turned tablet.
- [x] **5. One day through all parts** as a test (`test/screens/one_day_test.dart`): planned, eaten, estimated, done, written about, paid and saved for, then moved to a second device with a real backup. Sample data, pictures held both ways.
- [x] **6. Release** (`pubspec.yaml`, `settings_page.dart`, `build.yml`, `tool/check_apk.py`, `tool/device_check.py links`, `README.md`, `docs/RELEASE.md`). Nothing is released.
- [x] **7. Everything again**: all tests, emulators, Windows, browser preview by touch, then the demo. Found on the way and corrected: a screen reader now says what can be pressed and what every field is for, in all parts.
- [ ] The owner's answer.
