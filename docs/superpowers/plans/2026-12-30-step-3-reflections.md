# Step 3: Reflections implementation plan

**Goal:** a full-screen parchment page to write about any stretch of the day, with the stylus, a finger or the keyboard, on the tablet first, and working on the phone and Windows.

**Spec:** `docs/superpowers/specs/2026-12-29-dear-day-design.md`, Module 3. Owner's choices: `docs/DECISIONS.md` section 4d.

**Architecture:** rules in plain Dart (`lib/reflect/rules/`), two new tables, a store that is the only code touching them (`lib/reflect/store.dart`), and screens on top. The page is one text field under one layer of ink. Android's keyboard app turns the text pen's writing into text, exactly as in every other field (`lib/app/pen.dart`). Nothing new is downloaded and nothing leaves the device.

**Gate:** stop after the demo. Only the owner's acceptance ends Step 3.

## Rules every task follows

- Tests for rules come first. `flutter analyze` and every earlier test pass before each commit.
- No new permission, package, background work or timer that runs without someone writing.
- Touch targets at least 48 dp, layouts survive 2x text, contrast at least 4.5 to 1, no word cut in two.
- No personal data, private links or session IDs in code, tests or commit messages.

## How the page works

- **The paper has its own width** in units, and is shown larger or smaller to fill the screen. Text and ink are laid out in those units, so a line of text and the drawing beside it stay together when the tablet is turned. On Android the width is the screen's shorter side divided by the text size setting, on Windows the window's width divided by 1.2, never more than 1,000.
- A page without ink takes the width that suits the screen it is on. From the first ink stroke the width is kept with the page. On a much smaller screen such a page can also be moved sideways, so its text never gets tiny.
- Lines are 32 units apart, text is 19.3 units high, whatever emoji are in it.
- **Writing on any line:** the field is filled with empty lines down to the end of the paper, so a tap or a pen stroke on a lower line writes there. Only the text up to the last word is saved.
- The paper always has at least half a screen of empty lines below the last word or stroke, so it grows by itself.
- **Ink stays where it was drawn.** Each stroke is saved on its own as points with pressure. Thickness is the pen's width times 0.5 at no pressure to 1.5 at full pressure.
- **The eraser** removes the ink it touches and nothing else. A stroke that is rubbed in the middle becomes two.
- **Undo and redo** cover text, ink, eraser, mood and reactions in one line. Text typed without a pause of 1.2 seconds is one step.
- **Saving:** 0.6 seconds after the last change, and at once when the page is left or the app goes to the background. A reflection with nothing in it is not kept.

## Who may touch the page

- Text pen and eraser and ink pen with a stylus: the stylus writes, a finger scrolls.
- Once a stylus was used, the app remembers it. A finger then never draws until "Use finger" is pressed.
- While the stylus is on the page or just above it, and for 0.5 seconds after, every other touch is ignored: it does not scroll, tap or draw.
- The first time a stylus arrives, finger marks from the last 0.7 seconds are removed, because they were a wrist.
- Without a stylus, one finger draws with the ink pen and two fingers scroll. With the text pen one finger scrolls.

## Which stretch of time

- Today: the last 15 minutes, 30 minutes, 1 hour or 2 hours, the parts of the day that have begun, or an own start and end.
- An earlier day: a part of that day, or an own start and end. A day that has not come yet offers nothing.
- Times are minutes from midnight of the day, as in the other modules. An end that is not after the start belongs to the next morning. "The last 2 hours" just after Morning begins may start before it and still belongs to today.
- Reflections may overlap.

## Data (database version 4)

| Table | Holds |
|---|---|
| `reflections` | Day, start, end, text, mood, reactions, width of the paper |
| `strokes` | Its reflection, place in the pile, colour, width, points |

Points are stored in tenths of a unit as differences, with the pressure in one byte.

## Tasks

- [ ] **1. Rules** (`lib/reflect/rules/`): `ink.dart` (points, packing, thinning, erasing, outline), `paper.dart` (width, lines, filling and trimming the text), `span.dart` (stretches of time), `history.dart` (undo). Tests: packing and unpacking random strokes, erasing keeps everything outside the eraser, every point of a stroke is inked, the same line breaks both ways, early morning, past midnight, undo of mixed changes.
- [ ] **2. Storage** (`lib/core/db/database.dart`, `lib/reflect/store.dart`, `lib/core/backup.dart`): tables, version 4, update from versions 1 to 3, backups of versions 1 to 3, a kept version 4 file. Tests: only new strokes are written, removed ones go, undo brings the same ones back, removing a reflection removes its ink, an import keeps the ink.
- [ ] **3. Parchment** (`tool/build_parchment.py`, `assets/parchment/`, `lib/reflect/ui/parchment.dart`): sample A as a paper that fits any size. Tests: contrast of the text and every ink against the darkest spots of the paper.
- [ ] **4. The page** (`lib/reflect/ui/`): text, ink, tools, mood, reactions, time.
- [ ] **5. The Reflect tab:** the four parts of the day with small parchments on the tablet, two by two when upright, a list on the phone.
- [ ] **6. Screen tests** at every size of Steps 1 and 2, at normal and 2x text, plus flow, stylus, wrist, keyboard and turning the tablet.
- [ ] **7. GitHub Actions:** the emulator check writes on the page with the keyboard and with the pen in both ways, closes the app by force, and finds everything again.
- [ ] **8. Demo:** tablet pictures held both ways, private preview, test APK, checklist. Stop.

## Cases most likely to hurt a person

1. The app is closed or the battery dies while writing. At most the last second may be lost.
2. A wrist scrolls the page, draws or moves the cursor while the pen writes. It must do nothing.
3. Turning the tablet moves the text away from the drawing it belongs to. They must stay together.
4. Undo after erasing gives back less than was there. It must give back every stroke.
5. The update from Step 2 loses or changes entries. It must not touch them.
