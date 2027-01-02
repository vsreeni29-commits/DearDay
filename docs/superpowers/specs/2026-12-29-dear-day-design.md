# Dear Day: plan and architecture

Status: **approved by the owner on 29 December 2026**, with the corrections in section 8 applied. Each module still needs its own approval.

## 1. What we are building

One app that holds a person's day: what they plan and do, what they feel, what they eat, what they spend, and what they are saving towards. It should be bright and joyful enough that people want to open it, and clear enough for elderly users.

| Decided by the owner | Choice |
|---|---|
| Devices | Android phone, Android tablet with stylus, Windows PC |
| Storage | On the device only. No cloud, no account, no server |
| Moving data between devices | Backup file, exported and imported by hand |
| Audience | Owner, family and friends. Not on the Play Store |
| Repository | Public on GitHub |
| Cost | Every service and library must be free |
| Look | "Sky through the day". Phone uses Look A (Horizon: the app wears the current time of day). Tablet and Windows use Look B (One long sky: all four parts side by side) |
| Lock | None |
| Build order | Activity, Time (PERT), Reflections, Expense, Goals, Food |

### Not included

iPhone, iPad and Mac versions; cloud sync; app lock; several banks or cards; separate cash or UPI wallets (a UPI payment can be logged as debit); Play Store release.

### What would make this a failure

- Money totals or forecast dates that are wrong.
- Losing the owner's entries, for example during an app update.
- Battery drain.
- Crowded screens, above all on the writing page.
- Moving to the next module before the owner has approved the current one.

## 2. Ways to build it

| Approach | Good | Bad |
|---|---|---|
| **Flutter (recommended)** | One codebase makes a real Android APK and a real Windows app. Draws directly on screen, which suits stylus writing and rich colour. Can also run in a browser for previews. | The browser preview takes longer to load than a normal web page. |
| Web app wrapped as an APK | Easiest browser preview. | The app runs inside a browser window, Windows needs separate packaging, and stylus writing depends on the device's browser component. |
| Native Android (Kotlin) | Best possible Android integration. | Windows would need a second app, so double the work and double the bugs. |

## 3. Architecture

```
 Screens     Activity | Time | Reflections | Expense | Goals | Food
                 |        |        |            |        |      |
 Rules       routines   PERT    ink/text      ledger  forecast nutrients
             (plain calculation code: no screens, no database, fully unit tested)
                 |        |        |            |        |      |
 Storage     one SQLite database on the device + a folder for photos
                                   |
                       Backup file (export / import)
```

- **Flutter** (current stable 3.50) for the app, with the `material_ui` package, **Riverpod** for state, **Drift/SQLite** for storage.
- Rules are kept apart from screens so every formula can be tested on its own.
- Modules never read each other's tables directly. Each exposes a small interface, and the final integration step connects those interfaces.
- Every record has a permanent unique ID and a last-edited time.
- Money is stored in whole paise, never as decimals, so there is no rounding drift.
- Database changes are versioned, and every upgrade is tested with data from the previous version.

### Screen sizes

Phone: tabs along the bottom. Tablet and Windows: tabs down the side, with more shown at once. Text follows the device's font size setting, touch targets are at least 48 dp, and text contrast meets WCAG AA in every time-of-day theme.

### Battery

- No background service, no location, no constant checking.
- Reminders are handed to Android's own alarm system. Dear Day is not running in between.
- Recurring payments are worked out when the app is opened, so the app does not wake the device to do it.
- Colours change at the start of each part of the day, with no endless animation.
- The writing page redraws only the stroke being written.

### Backup

- One file holds everything: entries, handwriting and photos.
- Import **replaces everything** on that device with the contents of the file. There is no merging. The app says so clearly and asks for confirmation first, and keeps a copy of the data being replaced so a mistaken import can be undone.
- The app reminds you if you have not backed up for a while. Uninstalling the app or losing the device loses anything not backed up.
- The backup file is not password protected.

## 4. Modules

### Module 1: Activity tracker

- Day, week and month views. Tap a day to add an activity: time range, name, emoji, colour.
- The day is grouped into Morning, Afternoon, Evening and Night, and the theme follows.
- **Routines**: a set of activities that repeats on chosen weekdays, for a number of days or until an end date. Different routines can cover different sets of days.
- Editing a repeated activity asks: this day only, this day onwards, or all days.
- Mark each activity done or skipped, and correct the actual time. Day, week and month summaries show how much of the plan was followed.
- Optional reminder per activity, off by default.
- Overlapping activities are allowed, with a visible warning.
- Module 1 also delivers the app shell, the theme, the database and backup.

### Module 2: Time tracker (PERT)

- Per task: optimistic, most likely and pessimistic time, plus a priority.
- Estimate = (optimistic + 4 x most likely + pessimistic) / 6. Example: 20, 30 and 70 minutes gives 35 minutes.
- Enter a start time and tasks are laid out by priority with exact from and to times.
- A switch chooses between working around the day's routine and running straight through.
- A task is never split. If it does not fit a free gap it moves to the next gap that is long enough. Tasks that run past midnight are flagged.

### Module 3: Reflections

- Full-screen ruled parchment. Tools stay hidden until needed.
- Time range: 15 min, 30 min, 1 hour, 2 hours, or any custom from and to.
- Write with stylus or finger, or type. Pen pressure changes line thickness. **Once a stylus is in use, only the stylus writes.** Wrist and finger touches leave no marks, including a wrist that lands just before the nib. Confirmed as a must-have by the owner after trying the test page on their tablet.
- Colours, line widths, eraser, undo and redo. Saves automatically.
- Emoji and mood reactions from a palette, editable at any time.
- Handwriting is converted into real text shown in the app's own font (owner's request), on the device. When it converts, and what happens to the original ink, is settled with the owner before this module starts. It is free. The language file is downloaded once, then works offline. **Android only**, because Google's library has no Windows version.

### Module 4: Expense tracker

- One bank account and one credit card.
- Bank balance = opening balance + money in - money out.
- Card: limit, amount owed, and available credit (limit - amount owed).
- Paying the card bill counts as **spending on the debit side**: the bank balance goes down and it is included in debit usage. On the card side it is a **transfer**: the amount owed goes down and available credit goes up, with no new credit spending.
- Overall spending (debit and credit together) counts each purchase once, so a card purchase and the later bill payment for it are never added together.
- Every payment is deducted exactly once.
- **Speak an expense**, in Indian English: "I spent 250 rupees for lunch at 1 pm using credit card". The app fills in amount, purpose, date, time and card, and shows them on one card to confirm. If something was not said, it asks instead of guessing.
- Voice uses the device's own speech recognition. On some devices that service may send audio to its maker (such as Google) unless the offline language pack is installed. The app requests offline recognition where available.
- Salary is logged automatically on the payday, which can be edited. EMIs, rent and subscriptions are logged automatically on their due dates. The app cannot see the bank, so a failed payment has to be corrected by hand.
- Search, and filter by date, amount range, category and debit or credit.
- Debit versus credit usage by month, to support the goal of living on the debit side only. Changed by the owner on 31 December 2026: one chart with two columns for every month, money in (green) and money out (debit in blue, with the credit card in red on top), so that it is seen at once whether more was spent than came in.

### Module 5: Goal seeker

- Savings goals and loans, in the owner's priority order. Each has a monthly amount.
- Loans use balance owed, yearly interest rate, EMI and next due date, on a monthly reducing balance.
- When a goal is reached or a loan closes, its monthly amount moves to the next goal by priority, and every date is recalculated.
- Example: a 15,000 EMI ends in December 2028. A 6,00,000 car goal at 12,500 a month from January 2027 would finish in December 2030. With the freed 15,000 added from January 2029, it finishes in **November 2029**.
- Forecasts are calculated month by month and are exact for the numbers entered. A bank's own figures can differ slightly because of its rounding, day counting or charges.
- Savings are assumed to earn no interest unless a rate is entered.
- Changed by the owner on 31 December 2026, after testing Step 5. The owner says what is wanted and by which month and year, and the app says how much to save each month:
  - Every recurring payment in Money is offered in Goals and can be tagged as the EMI of a loan or as the payment for a goal.
  - A loan first shows when it is closed by its EMIs alone, then how much extra closes it by the month the owner chooses. The extra is paid every month, or saved in an RD or FD and paid once a year, or saved in an RD until that month.
  - The amounts come from what is really left: what comes in, less EMIs, other recurring payments and what is really spent besides. The highest goal gets its money first.
  - When more is spent, the dates move later by themselves.

### Module 6: Food log

Facts checked on 29 December 2026 by opening the actual data:

| Source | Contents | Choline | Selenium | Licence |
|---|---|---|---|---|
| USDA SR Legacy | 7,793 foods, 7,533 with cup or piece weights | 59% of foods | 88% of foods | Public domain (CC0) |
| USDA FNDDS 2021-2023, added on 1 January 2027 | 5,423 foods and dishes as they are eaten, such as idli, sambar, chapati and dal | 100% | 100% | Public domain (CC0) |
| Indian Food Composition Tables (npm package) | 542 raw Indian foods | none | 435 foods | Package is MIT; the original tables are by ICMR-NIN |
| Indian Nutrient Databank | 1,014 cooked Indian recipes, with bowl, piece and plate servings | none | 991 recipes | None stated |
| Open Food Facts | Packaged foods by barcode (an Indian Maggi packet was found) | rarely | rarely | Open database licence, credit required |

- USDA and raw Indian foods ship inside the app and work offline. Built in on 1 January 2027: 13,657 foods from the three open tables and 14,769 packaged products sold in India.
- The Indian recipe file is imported once on each device by the owner. It is not placed in the public repository.
- Changed by the owner on 1 January 2027: packaged products sold in India are built into the app, and a product that is not among them is typed in from its label once. The app stays without internet permission. Scanning uses the camera on Android; on Windows the number is typed.
- Log by cups, pieces or grams. Shows calories, macros, vitamins, minerals, choline and selenium.
- **A missing value is shown as "not measured", never as zero.** Daily totals say when they are incomplete. No source here covers iodine.
- Daily targets are worked out from weight, height, age, lifestyle, a goal and a pace, with the source of each number, for calories and all main and small nutrients. A number the owner types in counts instead. Each target says how much of it is fulfilled. Asked for by the owner on 2 January 2027, details in `docs/DECISIONS.md` section 4k.
- **Photo**: a model on the device suggests the dish, the owner confirms it and enters the amount. A photo cannot show weight, oil or sugar, so it never sets calories by itself.
- Photo limits known today: the best freely licensed Indian model found covers 80 dishes, and its author reports 75% accuracy. It is 343 MB before shrinking. A general model of about 10 MB covers 101 mostly Western dishes. Before this module starts, both are measured and the owner chooses using real numbers.
- Changed by the owner on 1 January 2027, after the measurement: a newer model of 26 MB under the Apache licence is used. It had the right dish among its first three guesses for 86% of the test pictures, the two models above for 29% and 1%.
- Added by the owner on 1 January 2027: the day is divided into Morning, Afternoon, Evening and Night. Body weight is kept with a curve, and since 2 January 2027 the waist too. A small copy of a photo stays with the entry.

### Final step: connecting the modules

| Link | What it does |
|---|---|
| Time to Activity | Every task that has a time stands among the day's activities by itself, in day, week and month, and counts. It is the same task in both places. Chosen by the owner on 2 January 2027 |
| Activity to Reflections | Write a reflection for an activity's time range, and the same for a task |
| Activity to Food | Open the food log from a meal activity. Logging food ticks the meal, with "Undo". Chosen by the owner on 2 January 2027 |
| Expense to Goals | Salary, every recurring payment, EMIs and real spending feed the forecast and move its dates |

## 5. How each module gets approved

1. Confirm that module's remaining details with the owner.
2. Write automated tests for the rules first, then build.
3. Run all tests, including every earlier module's.
4. Send screenshots for phone, tablet and Windows sizes.
5. Give a live preview link and a test APK for the owner's own devices.
6. Fix what the owner finds, adding a test for each bug.
7. **Stop. Only the owner's approval starts the next module.**

### What can and cannot be tested before the owner sees it

- Tested here: every formula, saving and reloading, screens at all three sizes, upgrades, backup and restore.
- **Only the owner can truly test**: how the stylus feels, voice recognition of their accent, reminders on their phone model, and real battery use. Each module comes with a short checklist for these.

## 6. Delivery through GitHub Actions

- Every change runs the tests.
- Each module produces a test APK, and approved versions become a GitHub Release with the APK and a Windows download.
- Android only installs an update over the old version, keeping its data, if both are signed with the same key. The key is stored in the repository's secrets by the owner, never in the public code, with step-by-step instructions in `docs/RELEASE.md`. Only the run of a version tag reads it, and only after every check passed are the files offered.
- Live preview: a private page, proven in Step 0. Preview data is sample data and stays in that browser.
- Android will warn about installing from outside the Play Store. Windows may show a similar warning, because removing it needs a paid certificate.

## 7. Order of work

| Step | Result | Gate |
|---|---|---|
| 0 | Done. Owner picked Look A for phone and Look B for tablet and desktop. Live preview works on the owner's tablet, with stylus pressure | Approved |
| 1 | Activity tracker, app shell, backup, first APK | Owner approval |
| 2 | Time tracker (PERT) | Owner approval |
| 3 | Reflections, then handwriting to text | Owner approval |
| 4 | Expense tracker | Owner approval |
| 5 | Goal seeker | Owner approval |
| 6 | Food log | Owner approval |
| 7 | Connecting the modules, full retest, release | Owner approval |

## 8. Confirmed by the owner

1. Morning is 5 am to 12 pm, Afternoon 12 to 5 pm, Evening 5 to 9 pm, Night 9 pm to 5 am, editable in settings.
2. Paying the credit card bill is new spending on the debit side and a transfer on the credit card side.
3. One bank balance is shown, called the available balance. Every payment is deducted only once.
4. A spoken expense shows a quick confirm card, and is logged once confirmed.
5. Salary is logged automatically on the payday, and the payday is editable.
6. PERT tasks are never split. A task moves to the next free gap that fits it.
7. Importing a backup replaces everything. It does not merge.
8. Currency is Indian rupees and the app's text is in English.
