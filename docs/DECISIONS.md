# Dear Day: decisions

What the owner has decided, what is still open, and what is only a proposal.
The full specification is `docs/superpowers/specs/2026-12-29-dear-day-design.md` (the "plan"). This file does not replace it. Where a newer entry here is more specific than the plan, the newer entry applies to that point only.

Evidence labels: **commit** means it is recorded in the plan at that commit. **owner answer** means the owner chose it in the working session on that date and this file is its first record in the repository.

## 1. Approvals

| Date | What was approved | Evidence | What it does not cover |
|---|---|---|---|
| 2026-12-29 | Architecture and the staged plan, with corrections D1 to D8 | commit `b22eaeb` | Accepting any future build, a public release, or a Git push |
| 2026-12-29 | Step 0: design choice and the private preview, including stylus pressure on the owner's tablet | commit `bfab34a` | Step 1 or later |
| 2026-12-29 | Building Step 1, and committing and pushing Step 1 work to `claude/lucid-tesla-jgy7la` without asking each time | owner answer | Accepting Step 1, merging, force-pushing, releasing, or pushing after Step 1 ends |
| 2026-12-30 | **Step 1, Activity Tracker, accepted.** "I approve. The step one, the activity tracker. Yeah, you have fixed everything as I asked" | owner answer | Accepting Step 2 or later, merging, or a release |
| 2026-12-30 | Building Step 2, and committing and pushing Step 2 work to `claude/lucid-tesla-jgy7la` without asking each time | owner answer | Accepting Step 2, merging, force-pushing, releasing, or pushing after Step 2 ends |
| 2026-12-30 | **Step 2, Time (PERT), accepted** with the corrections of section 4c. "Sure, I accept. Let's proceed to the step 3." This also opens Step 3 for planning and building | owner answer | Accepting Step 3 or later, merging, or a release |
| 2026-12-30 | Step 3 work may be committed and pushed to `claude/lucid-tesla-jgy7la` without asking each time | owner answer | Merging, releasing, or pushing after Step 3 ends |
| 2026-12-31 | **Step 3, Reflections, accepted with one correction** (section 4e). "Other features are fine. And we can just make this one change and we can proceed to step 4." This also opens Step 4 for planning and building | owner answer | Accepting Step 4 or later, merging, or a release |
| 2026-12-31 | Step 4 work may be committed and pushed to `claude/lucid-tesla-jgy7la` without asking each time | owner answer | Merging, releasing, or pushing after Step 4 ends |
| 2026-12-31 | **Step 4, Expense, accepted** with the corrections of section 4g and the chart with two columns. "I approve the changes. Go ahead and move to the next step or the next module." This also opens Step 5 for planning and building | owner answer | Accepting Step 5 or later, merging, or a release |
| 2026-12-31 | Step 5 work may be committed and pushed to `claude/lucid-tesla-jgy7la` without asking each time | owner answer | Merging, releasing, or pushing after Step 5 ends |
| 2027-01-01 | **Step 5, Goals, accepted** with the corrections of section 4i. "I accept step 5 goals, so they are fine. So you can go ahead." This also opens Step 6 for planning and building | owner answer | Accepting Step 6 or later, merging, or a release |
| 2027-01-01 | Step 6 work may be committed and pushed to `claude/lucid-tesla-jgy7la` without asking each time | owner answer | Merging, releasing, or pushing after Step 6 ends |
| 2027-01-02 | **Step 6, Food, accepted** with the corrections of section 4k. "It's good, proceed to step 7." This also opens Step 7 for planning and building | owner answer | Accepting Step 7, merging, or a release |
| 2027-01-02 | Step 7 work may be committed and pushed to `claude/lucid-tesla-jgy7la` without asking each time | owner answer | Merging, releasing, or pushing after Step 7 ends |

**Working agreement (2026-12-29, owner answer):** never assume. Ask when something is unclear or forgotten. When earlier context has been lost or a new session starts, tell the owner, say what is missing, and give them text to paste. On 2026-12-31 the owner asked again that the latest change always goes into these documents, so nothing is lost when a conversation is shortened. The text to paste is kept in `docs/HANDOFF.md`.

Step 7: no acceptance has been given. Silence, a session reset, a general "continue", a demo or passing checks never count as acceptance.

**The owner's device (2026-12-30, owner answer):** a OnePlus Pad Go 2 tablet with stylus, on OxygenOS 16, which is Android 16. "We are purely developing it for" this tablet. The owner asked for this to be recorded here. **Tablet first, keep the others:** everything is designed, shown and checked for this tablet. The phone and Windows versions keep working through automatic tests and need no review by the owner.

## 2. The eight confirmed answers (2026-12-29, commit `b22eaeb`, clarified by the owner the same day)

**D1. Editable day periods.** Morning 05:00 to 12:00, Afternoon 12:00 to 17:00, Evening 17:00 to 21:00, Night 21:00 to 05:00 the next day. Editable in settings. Each start is included and each end is excluded, so every minute belongs to exactly one period. Activity grouping and theme changes use the same settings.

**D2. Credit card bill payments.** Reduces the bank balance once and counts as new debit-side spending. On the card side the same event is a transfer: debt goes down, available credit goes up, no new credit purchase. Combined spending counts each purchase once, so debit usage and credit purchases are never simply added together. Repaying an earlier month's purchase is debit usage this month, not a second purchase.

**D3. One bank balance.** One bank figure called "Available balance". Each confirmed payment affects the right balances once. The card keeps its own limit, amount owed and available credit. The same event cannot post twice, but two separate purchases of the same amount can.

**D4. Voice confirmation.** One editable quick-confirm card shows amount, purpose, date, time and debit or credit. Missing information is asked for. Nothing is saved before confirmation. Cancelling changes nothing. Confirming the same draft again does not duplicate it.

**D5. Editable payday.** Salary posts automatically on the chosen payday, which can be edited. Due entries are caught up when the app opens, without duplicates on later opens. Unresolved timing cases are asked about when Expense is built.

**D6. PERT tasks stay whole.** A task goes into one continuous free gap. If the gap is too short, the whole task moves to the next gap that fits.

**D7. Replace-only restore.** Importing a backup replaces everything on that device and never merges. It needs a clear warning, explicit confirmation and a recoverable safety copy of the data being replaced. Backup import is unrelated to project checkpoints.

**D8. Language and currency.** English interface. Indian rupees (INR, ₹). Money is stored in whole paise.

## 3. Step 0 choices (2026-12-29, commit `bfab34a`)

- **Look:** "Sky through the day". Phone uses Look A (Horizon), with navigation at the bottom. Tablet and Windows use Look B (One long sky, all four periods side by side), with navigation at the side.
- **Stylus only:** once a stylus is in use, only the stylus writes. A wrist or finger leaves no mark, even when the wrist lands just before the nib. Reason: on the first test page the owner's wrist left marks while writing.
- **Handwriting to text:** handwriting becomes real text in the app's own font, on the device. Timing and the fate of the original ink are settled in section 4d.
- **The stylus writes everywhere:** wherever something can be typed, in every module, it can be written with the stylus and becomes ordinary text, as in the tablet's other apps. Owner's request after testing Step 1, 2026-12-29. This settles short fields. The larger writing pages of Reflections are settled in section 4d.

## 4. Step 1 choices, Activity Tracker (2026-12-29, owner answers)

| Question | Decision |
|---|---|
| A new routine covers days that already have a routine | Ask each time: list the affected days, then choose "take over" (the old routine returns by itself afterwards) or "show both" |
| An activity's time passes and it was not marked | Leave it open. It is not counted as done and can be marked later |
| Something at 1 am after Tuesday night | Belongs to Tuesday's Night. A day in the app runs from Morning start to the next Morning start |
| First day of the week | Monday |
| Month view | Each date is a small sun that fills as that day's activities are completed: all done, partly done, none done, or not yet |
| Week view on the phone | One row per day with its emojis and how much is done. Tablet and Windows show seven days side by side |
| Reminder time | Chosen for each activity: at the start, or 5, 10, 15, 30 or 60 minutes before. Reminders stay off by default |
| Extra details on an activity | A short note. All-day activities were offered and not chosen |
| Backup reminder | After 7 days without a backup |
| A routine's weekdays or dates are changed | The change starts today. Past days stay as they were |
| Tabs for modules that are not built yet | Hidden until that module is built |
| Where Day, Week, Month, Routines and Settings sit on the phone | At the top, on the sky. Day, Week and Month on the left, Routines and Settings icons on the right |
| A day was changed by hand, then the activity is changed for all days | The hand-made change on that day stays |
| Phone rotation | Upright only. The tablet works both ways |
| Android signing key | Decide later. **Decided on 2 January 2027, see section 4l.** Until there is a key an APK is for testing only: a later version may need the app removed first, which deletes its entries, so no real entries should go into it |

## 4b. Step 2 choices, Time (2026-12-30, owner answers)

| Question | Decision |
|---|---|
| How a task gets its priority | Drag into order. The task at the top comes first. No labels or numbers |
| A task does not fit the next free gap, but a less important one does | A switch on the plan, chosen each time: fill the gap with the smaller task, or keep the strict order |
| How task lists are kept | One list per day with its own start time. The app offers to bring unfinished tasks to today. Nothing moves without a yes |
| What is recorded for a task | A tick. The real time can be entered and is shown beside the estimate |
| A task ends earlier or later than planned | A button, "Plan the rest from now". Times change only when it is tapped |
| Break between tasks | Chosen for each day beside the start time: none, 5, 10 or 15 minutes. None at first |
| Activities already in the day (2026-12-29) | Chosen each time: work around them, or run straight through |

## 4c. Corrections to Step 2 after the owner's test (2026-12-30)

The owner tried Time and asked for these corrections. They accepted the corrected version on 2026-12-30:

| Topic | Decision |
|---|---|
| When a new task starts | At the current time, not at the next quarter hour and not at the end of the list |
| Something is already planned at that time | Say what it is, and let the owner choose: pick a time, take the next free slot, or push the others |
| Changing the order | Long press on a task in the plan and slide it. It takes the place and start time of the one it is slid above, and that one follows after it. Example: A 12:00 to 12:15 and B 12:15 to 12:45. B slid above A gives B 12:00 to 12:30 and A 12:30 to 12:45 |
| A day's page | Shows only that day. Tasks and activities of the next day never appear in it, whatever the switches say. This replaces "tasks may move into the next day" in section 7b |
| A push or a slide reaches an activity of the Activity tab | Ask each time: move the activity as well, for that one day only, or keep it and let the task continue after it |
| A task no longer fits into its day | It is listed on that day under "Does not fit today", with a button that moves it to the next day. Nothing moves without a tap |
| Where a day ends in Time | When the next Morning starts, as in the Activity tab. 12:30 at night still belongs to the day before |
| Free time between tasks, after a push or a slide | A later task keeps its time unless something now overlaps it. Free time does not close up |

## 4d. Step 3 choices, Reflections (2026-12-30, owner answers)

| Question | Decision |
|---|---|
| How stylus writing becomes text on the parchment | **Two pens.** A text pen turns writing into text at once, as in the other fields, and the handwriting disappears. An ink pen keeps handwriting and drawings as they are, with colours and pressure. Ink cannot become text later |
| Internet access | None. The plan's Google handwriting library is not used, because it downloads its language file and sends Google usage and device details. This replaces that part of the plan |
| A reflection longer than the screen | One page that grows. A finger scrolls it, the stylus only writes |
| Emojis | One mood for each reflection, also shown in the day's list. Several reactions under the reflection. Emojis inside the text from the palette. Movable stickers were offered and not chosen |
| The parchment's look | Like the old parchment of a wizard school in films: the owner named Hogwarts from Harry Potter. Drawn by us, nothing copied from the films. From three samples they chose **A, old parchment**: aged beige with brown torn edges |
| A page with both text and ink | Like real paper: a drawing stays where it was drawn, and text can be written over, under or beside it. If the text above grows long enough, it can run into the drawing |

## 4e. Correction to Step 3, accidental touches (2026-12-31, owner answers)

The owner wrote with the text pen and the hand kept moving the cursor to other lines, so a line could not be written in one go. "Accidental touches should be ignored. A proper touch can be taken into consideration."

| Question | Decision |
|---|---|
| Which touch of the hand may move the cursor | **Two quick taps on one spot.** Once the pen is in use on a page, a single touch of the hand never moves the cursor. The pen itself still places it with one tap. A finger can still scroll while nothing is being written |

## 4f. Step 4 choices, Expense (2026-12-31, owner answers)

| Question | Decision |
|---|---|
| Which days make one money month | The calendar month, from the 1st to its last day |
| A bill whose amount changes, such as electricity | On its due date it waits at the top of Expense with last month's amount filled in. The balance changes only when the owner confirms it |
| Speech when the tablet cannot do it offline | Speech is understood **only on the tablet**. If that is not possible there, the app says so, and the same sentence can be typed or written with the stylus and is understood in the same way. Nothing spoken is ever sent to Google or anyone else |
| Cash taken from the bank | Counts as spent at once, as one entry "Cash". What the cash is used for is not tracked |
| Credit card bill | The owner enters the due date once. A reminder comes 3 days before with the amount owed. The bank balance changes only when the owner confirms the payment. No statement day |
| Payday on a Saturday or Sunday | The salary is added on the chosen date anyway. One single salary can be moved to another day |

## 4g. Corrections to Step 4 after the owner's test (2026-12-31, owner request and answers)

The owner tested Step 4 on the tablet: "remaining of things are fine", with one fault and two additions. **Accepted on 2026-12-31:** "I approve the changes. Go ahead and move to the next step or the next module."

| Topic | Decision |
|---|---|
| Fault: the card's available balance did not go down | Every use of the credit card lowers what is available on it, just as debit lowers the bank. Cause: the set-up asked for "Limit" and "Owed now", and without the second number the card counted nothing |
| Balance on every transaction | Each one shows, in small letters below it, the closing balance and what it was before: "Closing balance ₹19,000, was ₹20,000". A debit entry shows the bank, a credit card entry the card's available balance |
| Income | Any income is entered under its own button "Money in", next to "Money out". It is never under the expenses |
| The list | One list by day as on a bank statement, money in green with a plus. A switch shows all, only money in or only money out, each with its total |
| Words | The owner left the choice of words to the app: "Money in" and "Money out". "Cash out" would be mixed up with taking cash from the bank |
| The chart (owner, 2026-12-31, in two requests; the second one counts) | **Two columns for every month: money in, and money out.** Money in is green. Money out is one column made of debit, blue, with the credit card, red, on top of it, each as high as its share, growing with every entry. The purpose: to see at once whether more was spent than came in. The first request had been three columns side by side. The owner asked for it to be in all the documents, so that it is never forgotten |

## 4h. Step 5 choices, Goals (2026-12-31, owner answers)

| Question | Decision |
|---|---|
| How the app knows that the monthly amount was really saved | It asks once a month, on a day the owner chooses: "Did you save ₹12,500 for the car?" The answer is yes, another amount, or not this month. The forecast follows what really happened |
| Loan EMIs | Count by themselves on the due date. A failed or an extra payment is corrected by hand |
| Extra money on a loan | The EMI stays the same and the loan ends sooner |
| Who gets the money that a finished goal or loan frees | Always the highest goal on the list that is not reached yet, not the one below the finished one |
| What is entered for a saving goal | Either the monthly amount, and the app shows the date, or the wished date, and the app shows the monthly amount it needs. Chosen for each goal |
| Link with Money | Now, in Step 5, not in the last step. A loan can be filled in from an EMI that Money already has, and Goals shows what is left of the salary after EMIs and savings. Nothing is typed twice |
| Where saved money is kept | Chosen for each goal. **In the same bank account:** the available balance stays, and Money shows how much of it is set aside for goals. **Somewhere else**, such as a fixed deposit: the available balance goes down with an entry "Saved for Car", which is not spending and is not in money out |

## 4i. Corrections to Step 5 after the owner's test (2026-12-31, owner request)

The owner tested Goals on the tablet and found "some huge gaps in it". That first version was not accepted. Where this section and 4h differ, this one counts. The owner asked for it to be in all the documents, so that it is never forgotten. Built in `bffe9a7`, shown again and accepted on 1 January 2027.

**The purpose, in the owner's sense:** the owner does not know how much to save. The owner says what is wanted and by which month and year. The app says how much has to be saved each month, from the money that is really left, and keeps that true as life goes on.

| Topic | What the owner asked for |
|---|---|
| Recurring payments of Money in Goals | Every recurring payment that Money already has is offered in a list in Goals and can be tagged as the EMI of a loan or as the payment for a goal. Nothing is typed twice. Cause of the gap: the loan form only offered payments of the category "EMI and loans" |
| A loan, first question | "If I pay the EMIs alone, when is this loan closed?" The app answers this first, from what is owed and the tagged EMI |
| A loan, second question | "By which month and year do I want it closed?" The app says how much extra that needs, on top of the EMI |
| Ways to pay the extra | Every month to the loan. Or into a separate RD or FD that is paid to the loan once a year. Or into an RD until the chosen month, which then closes the loan |
| A saving goal | The app asks by which month and year it should be reached. No day is needed. It answers with the amount to save each month. Simpler than a loan, otherwise the same |
| What the amount is based on | What is left each month: what comes in, less EMIs, less all other recurring payments, less what is really spent besides. That last part, with the credit card in it, changes from month to month and is not known ahead |
| Priority | The order of the list, changed by sliding. The highest goal gets its money first |
| When spending goes up | The month and year of the goals move later by themselves, following what is logged in Money |

The details, asked as multiple-choice questions on the same day:

| Question | Owner's answer |
|---|---|
| How the spending besides recurring payments is worked out | The average of the last three full months. If the running month is already higher than that, the running month counts, so the dates move at once. Until there is one full month, the owner enters a rough amount |
| Whether the bank balance of today counts | The owner says how much of it. When a goal is added, the app shows what is available, and the owner chooses how much of it goes to this goal. The rest is not touched |
| How saving in an RD is entered in Money | The app asks once a month whether it was saved, as before, and enters it after the yes. It does not enter itself |
| What a lump sum does to a loan | The EMI stays the same and the loan ends sooner |

## 4j. Step 6 choices, Food (2027-01-01, owner answers)

| Question | Decision |
|---|---|
| Model that recognises a dish from a photo | The new small one, 26 MB (`PE-Core-S-16-384`, Apache 2.0). It compares the photo with a list of dish names, so it knows every dish whose name is in the list. Chosen from the measured results below. This replaces the two models named in the plan |
| A barcode that is not among the built-in products | The owner types the values from the label once, and the barcode is known from then on. **The app stays without internet permission.** This replaces the lookup on the internet in the plan. 14,769 Indian packaged products from Open Food Facts are built in |
| How a day of eating is divided | Morning, Afternoon, Evening and Night, the same four parts of the day as in Activity, by the time it was eaten |
| Body weight | Yes, with a curve. The weight is entered whenever the owner likes and is shown next to the calories. No advice and no diet plan |
| Photo of a meal | A small copy is kept with the entry, only on the device and in the backup file. It can be removed any time |

Decided earlier and still true: daily targets are typed in by the owner. The Indian recipe file is imported on each device and never put into the public repository. A missing value is shown as "not measured", never as zero. A photo never sets calories by itself: the owner picks the dish and enters the amount.

**Measured on 1 January 2027**, on pictures of 80 Indian dishes from the Khana collection, up to 25 of each dish. None of the models names this collection as its training data. The pictures are neater than photos taken in a kitchen, so real use will be somewhat worse.

| Model | Size | Knows, of the 80 dishes | Right dish in its first 3 guesses, of all pictures |
|---|---|---|---|
| PE-Core-S, chosen, among 330 names | 26 MB | all | 86% |
| PE-Core-T, among 330 names | 8 MB | all | 80% |
| 46 Indian dishes (`vit-indian-food-46`) | 87 MB | 40 | 42%, and 82% of the dishes it knows |
| 80 Indian dishes, from the plan | 343 MB | 29 | 29%, and 79% of the dishes it knows |
| 101 mostly Western dishes, from the plan | 10 MB | 9 | 1% |

## 4k. Step 6 corrections, Food (2027-01-02, owner request and answers)

The owner tested Food and asked for two corrections. "Everything else is fine otherwise." This replaces "no advice and no diet plan" and "the app suggests no numbers" of section 4j.

| Question | Decision |
|---|---|
| Units | Small amounts are written in mcg. Each nutrient has its proper unit everywhere |
| Who works out the targets | The app, from weight, height, age, lifestyle and a goal. It works out BMI and the energy the body uses, and from that targets for all main and small nutrients in the right proportion for this person. Typing one's own targets stays possible |
| Goals to choose from | Build muscle (bulk), lose weight, cut, lose fat, build muscle and lose fat, build muscle and lose visceral fat, build muscle and lose belly fat |
| What is fulfilled | Shown for every target |
| Tables for vitamins and minerals | **Indian first:** ICMR-NIN 2020 for sex, age and activity. Where India gives no number, the American one. Each target says where it comes from |
| After a new weight | **The app asks first**, with old and new targets side by side, and only when the change is big enough to matter |
| How fast | **A pace is picked:** gentle, steady or faster, all within safe limits, shown in kg per week and calories per day |
| Belly fat and visceral fat | Food and exercises cannot choose where fat goes, so these goals get the same calories as "build muscle and lose fat". **The waist is kept too**, with a curve like the weight, and compared with the height |

Choices made while building, which the owner was not asked about. They can change if the owner asks:

| Area | What was built |
|---|---|
| Every number and its source | In `docs/superpowers/plans/2027-01-02-food-corrections.md` |
| Own numbers | One that is typed in counts instead of the worked-out one until it is taken out. Protein, fat, carbohydrate and fibre are then shared out around it, so that the day still adds up. "Use only my own numbers" turns the working out off |
| Numbers typed in before | Saving the goal asks whether they stay or make way |
| One more goal | "Keep my weight", because somebody may have reached theirs |
| Limits of safety | Nobody below 19 gets worked-out targets. Losing weight is refused below a BMI of 18.5. Calories never go below what the body uses at rest, or below 1,200. The form says that these are estimates for healthy adults and when to ask a doctor first |
| Without a target | Water, alcohol, cholesterol and monounsaturated fat, with the reason on their page |
| When the app asks about new targets | When calories would change by 50, protein by 5 g, or a number of the table with a new year of age. "Keep the old ones" holds until it changes as much again |
| A day at a glance | How many targets are reached, the three furthest behind, and what is over its limit. Only what was measured counts |
| A nutrient's page | Where its target comes from, the average of the days before with entries, and a warning when it is more than what is safe every day for years |
| Earlier days | Keep the targets they had |

## 4l. Step 7 choices, connecting the parts (2027-01-02, owner answers)

| Question | Decision |
|---|---|
| How the tasks of Time show up in Activity | **By themselves, and counted.** Every planned task stands among the activities at its time, in the day, week and month. It is the same task: ticked or moved in one place, it changes in both. It counts towards how much of the day is done, such as the month's suns |
| A meal activity after its food was logged from it | It is ticked as done, with "Undo" |
| How the signing key is made | It is made in the working session and handed to the owner in the private chat, file and password. The owner stores both in the GitHub settings of the repository and keeps a copy. It never goes into the repository, a record or a commit message. The owner was told that the key has then been in the chat |
| The release | Asked for separately, after Step 7 is accepted |

The links themselves come from the plan: Time to Activity, Activity to Reflections, Activity to Food, and Money to Goals, which has been there since Step 5.

Details chosen while building. The owner was not asked about these one by one and can change them:

| Area | What is built |
|---|---|
| A task in Activity | Carries a small hourglass in front of its time. Ticking it is the tick of Time, pressing it opens Time's own sheet. A finished one also says how long it really took |
| A task that does not fit its day | Has no time, so it stays on the Time page only and does not count |
| What counts | Planned tasks with their estimate, finished ones with the time they really took, or else their estimate |
| Planning in Time | Still works around activities only, never around its own tasks. Reminders stay with activities, as chosen in Step 2 |
| New activity | Is offered a time that no activity and no task has |
| "Write about it" | Stands in the sheet of an activity or a task as soon as it has begun, or is done, and not on a skipped one. The page gets its time, the real one if that was entered. Once something was written about exactly that time, the button says "Read what you wrote" |
| "Log food" | Stands in the sheet of an activity that is a meal by its words, or by its emoji when the words say nothing. "Cook dinner" and "Buy snacks" are not meals. Not on a day to come |
| The time of that food | The meal's start, or now if it is eaten earlier |
| What ticks the meal | The first food logged there. Taking all of it back in the same window takes the tick away. A meal that was done before keeps its own mark and time. "Undo" in the message takes back the tick only, the food stays |
| Where a message stands | Above the row at the bottom, 540 wide on a tablet. Before, it covered Day, Week, Month, the days and Settings on a tablet, and the tabs on a phone, for up to 8 seconds. Inside an open window it stays at the bottom edge |
| The version | 1.0.0. The number in Settings, in the files and in the notes of the release must agree, which a test checks |
| How a release starts | Only by a version tag, and only after every check passed once more on the very files that are offered. Every other push rehearses all of it except the publishing, with a key that is thrown away. `docs/RELEASE.md` says each step |
| Two secrets, not four | `DEAR_DAY_KEY_FILE` and `DEAR_DAY_KEY_PASSWORD`. Only the run of a version tag reads them. The fingerprint of the key is public and stands in the repository, so an app signed by another key is never released |
| With a screen reader | Everything that can be pressed says so, and every field says what it is for, in all six parts. Nothing was moved on the pages for it |
| From the test app to the released one | They are two apps side by side. The entries move by a backup, which the emulator does as well |

## 5. Reproducing the chosen design

Sources, best first:

1. The owner's private Claude artifact titled "Dear Day design samples". It holds every artboard for both looks. Its link is not stored here because this repository is public.
2. The values below, copied from the generator that drew those artboards. The generator itself is not in Git.

**Font:** Anek Latin, variable width and weight, SIL Open Font Licence. Headings are wide (`wdth` 112 to 115, weight 700 to 750).

| Period | Sky | Rings, outer to inner | Sun or moon | Hills, back to front | Ground | Text on ground | Soft text | Text on sky | "Now" highlight and its text |
|---|---|---|---|---|---|---|---|---|---|
| Morning | `#FFB41F` | `#FFC548` `#FFD776` `#FFE9A6` | `#FF4B3E` | `#F98A2B` `#E4513B` `#8E1F45` | `#FFEBA6` | `#4A1030` | `#7A3350` | `#4A1030` | `#D7263D`, `#FFFFFF` |
| Afternoon | `#0A78D1` | `#2C96E8` `#5DB7F5` `#9BDCFD` | `#FFE03A` | `#1FC492` `#0A9A7A` `#075F63` | `#DDF3FF` | `#06294A` | `#2F567A` | `#FFFFFF` | `#FFD92E`, `#06294A` |
| Evening | `#CF1F6D` | `#EC4568` `#FB6A50` `#FF9A3D` | `#FFD63F` | `#A81D7C` `#74176B` `#470F52` | `#FFE0DA` | `#470F45` | `#7B3A6C` | `#FFFFFF` | `#FFB92B`, `#470F45` |
| Night | `#1C1F7A` | `#2A2F96` `#3A42B4` `#4E59D2` | `#FFF0B8` | `#171A66` `#10124E` `#0A0B36` | `#14164F` | `#F6F3FF` | `#C3C4F2` | `#FFFFFF` | `#FFD65A`, `#14164F` |

- Navigation background is the front hill colour. The selected tab uses the "Now" colour, except in Morning, where it is `#FFC93C` with text `#4A1030`.
- Activity colours: coral `#FF8E80`, mint `#66E0B4`, azure `#84CFFF`, lemon `#FFDD57`, lilac `#CDAEFF`, pink `#FFA3CF`, with text `#2B0F33`.
- **Look A phone** (390 x 844 sample): 330 px sky scene with weekday, date and time, a Monday to Sunday strip on the front hill, then the current period's activities, then a coloured bar for the next period. Bottom navigation is 80 px with six tabs: Activity, Time, Reflect, Money, Goals, Food.
- **Look B wide** (1180 x 820 tablet and 1440 x 900 desktop samples): side navigation of 104 px on tablet or 212 px on desktop, four equal sky columns, a dotted sun path across the top 250 px, period headings below it, activity cards, and three layers of hills at the bottom. The current activity is a white card with a 5 px ring in the sun colour.
- The samples do not show where Day, Week, Month, Routines and Settings are opened from (answered for the phone in section 4), or a day picker and those controls on wide screens.

**Stylus rule as built in the throwaway test page:** the first pen contact or hover locks the page to the pen, removes any finger stroke in progress and any finger stroke that ended in the last 700 ms, and ignores touch until "Use finger" is pressed. The 700 ms value is an engineering choice that has not been tuned on real hardware.

## 6. Open questions for the owner

**Before the first APK that will hold real entries**

1. How the Android signing key is created and handed over is answered in section 4l. It is made right after the owner accepts Step 7, with the steps of `docs/RELEASE.md`, and its fingerprint goes into the repository before the first version tag.

Questions 2 and 3, about handwriting on the writing pages, are answered in section 4d.

The choice of the food photo model is answered in section 4j.

## 7. Choices made while building Step 1

The owner was not asked about these one by one. They were part of the version the owner accepted on 2026-12-30, and can still change if the owner asks.

| Area | What was built |
|---|---|
| Privacy | The APK has no internet permission. Android's cloud backup and phone-to-phone copying are off, so data moves only with the app's own backup file |
| Changing an activity in a routine | Asks: only this day, this day and later, or all days |
| Changing the four start times | Activities keep their clock times. Only the part they are shown in changes |
| How long a routine runs | Type a number of days or pick a last day; each fills in the other. Empty means no end. Moving the first day keeps the number of days |
| Stopping a routine | "Stop from today" keeps the past. "Delete with its history" removes it everywhere |
| A routine takes over a day where something was already marked | The marked activity stays visible |
| New activity | Starts at the next free half hour in the part of the day on screen. An overlap is pointed out but allowed |
| Emoji | Suggested from the name, can be changed. No flags |
| Reminders | Handed to the device 30 days ahead, at most 400, because some phones refuse more than 500. The last one asks to open the app. None for done, skipped or removed activities. Android drops them when an app is force-stopped, so they are set again the next time Dear Day opens |
| Backup file | One file, not locked with a password. The app says so. "Later" on the 7-day reminder waits until tomorrow |
| After an import | One safety copy of the replaced data is kept, and "Undo the last import" brings it back |
| Phone day view | The current part is open, the other parts are coloured bars below it. Tap the date to pick another day, swipe the week strip for other weeks |
| Wide day view | Routines and Add activity at the top right. View switch and week strip on the ground at the bottom. An upright tablet or small window shows two parts beside two parts. Four columns appear only when names fit without being cut |
| Week on wide screens | Opens scrolled to the current part of the day. In narrow columns the name goes under the emoji |
| Pen in a field | Android's own keyboard app reads the handwriting, so nothing is added to the APK. It needs Android 14 or later and a keyboard that supports it, such as Gboard. A pen that moves on a field always writes. A pen tap chooses the field and raises the keyboard. Writing leaves the keyboard down. Beside a field the pen moves the page |
| No key yet | The APK is a separate app called "Dear Day Test", so it can never replace or mix with the real one |

## 7b. Choices made while building Step 2

The owner was not asked about these one by one. They are listed in the Step 2 demo and can change if the owner asks.

| Area | What was built |
|---|---|
| Estimate | Rounded up to a whole minute. The form shows the sum it comes from |
| The three times | Each from 1 minute to 24 hours, in the order optimistic, most likely, pessimistic. Otherwise the task cannot be saved and the form says why. "1:30" is read as 90 minutes |
| When a new list starts | At the current minute for today, at 9:00 am for another day. It can be changed at any time |
| Break | Kept between two tasks, not between a task and an activity |
| Working around activities | Skipped activities leave their time free |
| Work that does not fit in the day | Listed above the plan under "Does not fit today" with a button for the next day. The box shows the first two and how many more there are |
| Running straight through | A task that falls together with an activity says which one |
| Ticking | Moves nothing. Finished tasks go to the bottom of the list and keep their place in the plan |
| Unfinished tasks | Offered on today's page. "Choose" shows them all. The ones not brought stay on their day and are not offered again |
| Tablet, both ways | Start time, break, switches and tasks on the left, the plan on the right, opened at the current moment |
| Phone | Two views, Tasks and Plan. The settings are behind one button. Activity and Time are tabs at the bottom |
| Boxes for minutes | A finger gets number keys. The pen gets an ordinary text field, because Google does not say that handwriting works in number fields. A newly written number replaces the old one |

Choices made while building the corrections of section 4c, also not asked one by one:

| Area | What was built |
|---|---|
| A new task on another day | Suggests the first free time after the first tasks of that day |
| Now is a break between two tasks | The new task starts after the break, without a question |
| "Pick a time" onto something | The same question comes again for that time |
| Sliding | Works with a finger, the pen and a mouse, in the plan and in the list. A press of 0.4 seconds lifts a task, as in the rest of Android. The lifted task shows the time it would get. The page follows at its upper and lower edge. Letting go outside the plan changes nothing |
| Slid above another task | Takes exactly that start, also when it has already passed |
| Slid onto free time | Starts where the free time starts, or now if that is later |
| Slid to just above an activity | Goes into the free time before the activity |
| Slid down within tasks that follow each other without a gap | The group keeps its start and the others move up |
| Finished tasks | Never move, and cannot be slid |
| An activity in the way | The question names the time it would get. When it then meets another activity, that one is asked about as well. A note says so when an activity could not move after all |
| Removing a task | Leaves its time free |
| Changing a task, and "Plan the rest from now" | Go around activities and do not ask to move them |
| Where the plan begins | At the first task, so earlier activities are not on it. An activity of the evening before is only there if it runs past this Morning |
| Without sliding | A screen reader gets "Move up" and "Move down" for each task |

## 7c. Choices made while building Step 3

The owner was not asked about these one by one. They are listed in the Step 3 demo and can change if the owner asks.

| Area | What was built |
|---|---|
| Choosing the time | Besides 15 minutes, 30 minutes, 1 hour, 2 hours and own times, the parts of the day that have begun are offered. Reflections may overlap |
| Another day | An earlier day can be written about, by its parts or own times. A day to come cannot |
| Where it is shown | In the part of the day its time begins in, oldest first |
| Pen on opening a page | The text pen. The ink pen's colour and thickness are remembered, the pen itself is not |
| Ink | Six colours (brown, blue, green, red, violet, copper), three thicknesses. Pressure makes a line half to one and a half times as thick |
| Eraser | Takes only the ink it touches. A pen with an eraser at its other end can use that at any time |
| Finger | Once a stylus was used on the device, a finger only moves the page until "Use finger to draw" is pressed. Without a stylus one finger draws and two fingers move the page |
| Wrist | While the pen is on the page or just above it, and for half a second after, every other touch is ignored, on the page and on its buttons. What a finger drew in the last 0.7 seconds before the pen came is removed |
| Hand beside the text pen (correction, 31 Dec 2026) | Once a pen was used on an open page, one touch, a long press or a sliding hand never moves the cursor, chooses words or raises the keyboard. Two short taps within 0.35 seconds and 24 dp of each other do, with no other touch beside them. A finger moves the page from 1.5 seconds after the last pen contact or new word. The handle under the cursor is hidden, because the hand rests there. On a page where no pen was used, one tap works as in every field |
| Undo | One line for text, ink, eraser, mood and reactions. The last 300 steps, until the page is closed |
| Saving | 0.6 seconds after the last change, and at once on leaving the page or the app. A page with nothing on it is not kept |
| Turning the tablet | The paper keeps its own width, so lines break at the same words and drawings stay beside them. A page drawn on the tablet can be moved sideways on the phone |
| Moods | Twelve faces with names, or any other emoji |
| Leaving | Done and Back both save first. If saving does not work, the page stays open and says so. Only the owner can give the last changes up |
| Deleting | Asks first, then removes text, ink and emoji for good |

## 7d. Choices made while building Step 4

The owner was not asked about these one by one. They are listed in the Step 4 demo and can change if the owner asks.

| Area | What was built |
|---|---|
| Starting | The bank balance, what is available on the card and its limit are written once. Entries of that day and later change them, earlier ones do not. Every part can be left out and added later. One number alone for the card means that nothing was owed at the start |
| Putting a balance right | Changes the balance only, never the entries. The closing balances on the entries move with it, because the first balance was not right |
| Closing balance | Is worked out from the entries each time and not stored, so it follows when an earlier entry is changed or deleted. Entries from before the first balance and those still to come have none. Paying the card bill shows both, the bank and what is available on the card |
| Money in and money out | Money that came back counts as money in. The card bill is listed under money out, but its amount stands apart, because its purchases were counted when they were made. What is still to come is not in the totals |
| The switch above the list | Works for a month and for a search. It goes back to "All" when it would hide an entry that was just saved |
| The chart | Is called "Money in and out". A line above it says how much more came in than went out in the chosen month, or the other way round. Below it stand money in, money out, and what of it was debit and credit card. Money in and money out are the same numbers as above the list: money that came back is in money in |
| The card bill in the chart | Is not part of money out, because its purchases are in the red part already. Counting it again would show the same spending twice, which D2 rules out for overall spending. A line below the chart says so in months with a bill. "Used by debit" at the top still has it, because the money did leave the bank |
| Colours of the chart | Green `#0A7A42`, at night `#3CCB7F`, blue and red as before, chosen so that all three can be told apart also by eyes that do not see red and green. A small gap parts the red from the blue |
| Kinds of income | Salary, freelance and business, rent received, something sold, interest, gift, other, and the owner's own |
| Income in a sentence | "Cash in 500 from Ravi", "income of 2,000", "sold old phone for 5,000", "client paid me 15,000" are money in. "Petrol money in cash 300" stays an expense |
| Two entries within one second | Keep the order in which they were saved |
| What counts as debit | Bank purchases, cash taken out and card bills paid. A card bill is shown separately and is not counted as buying again. UPI, net banking and the like are debit unless "credit card" is said |
| An entry for a later day | Is in the list as "To come" and changes the balance on its day |
| A sentence | Is always shown for checking first. Nothing said about the day means now. After midnight the calendar day counts. A time without "am" or "pm" is guessed from what is likely and marked. "Card" alone, two amounts, or no clear category are asked |
| "200 and 50" | Both amounts and their sum are offered |
| Categories | A ready list that can be renamed, added to and put away. Entries keep a category that was put away |
| The same twice | Saving the same form twice makes one entry. Two real purchases of the same amount are two entries. An entry that looks like one that entered itself is asked about, and "the same" keeps the old one with the new amount |
| What enters itself | Every 1, 3, 6 or 12 months, with or without an end. The 31st becomes the last day of a shorter month. After weeks without opening the app, everything due is entered once with its own dates. One date can come on another day or be left out. Changing or ending it never changes the past |
| Made by hand before it was set up to repeat | An entry within a week with nearly the same amount counts as the first one, so rent is not entered twice |
| First salary | Enters itself from the next payday on |
| Card bill | Stays due for about ten days after its date. Payments in the 20 days before the date count for it |
| Searching | Looks in all months. Without words or limits the chosen month is shown |
| Speech | Only Android's recogniser that works on the device itself, in Indian English, or another English if the device has no Indian one. The microphone is asked for at the first press on "Speak" and stops as soon as the page is closed or the app is left. Android marks this way of calling it as outdated for a future version, so it must be looked at again then |
| Permission | The app may now ask for the microphone. It still has no internet permission |

## 7e. Choices made while building Step 5

The owner was not asked about these one by one. They are listed in the Step 5 demo and can change if the owner asks. The rows about months, amounts and RDs were brought to the corrections of section 4i.

| Area | What was built |
|---|---|
| Order of a month | On the 1st, savings and RDs with a rate earn. On its due day a loan grows by its interest and its EMI is paid. On the owner's day the monthly amounts go to the goals in the order of the list, as far as something is left, and then the freed money |
| What is left in a month | Income that comes every month, less every recurring payment from its first to its last month, less everyday spending. A payment every few months or once a year is spread over its months. A bonus once a year is not counted on. Without a monthly income nothing is limited, and the page asks for the salary |
| Everyday spending | Everything spent by debit and credit card that neither repeats nor belongs to a goal. The card bill is not counted again, its purchases are. A full month without any entry is left out, because then nothing was logged. What was paid by hand before it became recurring is not counted twice |
| Before the first full month | The forms ask "What do you usually spend in a month?" once. The guess can be changed under "Every month" until Money knows a full month. If the running month is already higher than the guess, the running month counts |
| Freed money | Goes on from the month after a goal is reached. What the highest open goal does not need goes to the next one in the same month. What the last payment of a goal leaves over moves on in the same month too, unless a loan's last EMI comes after the owner's day |
| A month without an answer | Is not counted as saved. Older months are asked first, because the later ones depend on them. "Yes to all of them" answers several at once |
| The question | Has the answers "Yes", "Another amount" and "No". It says how much of the amount is freed money. Every answer can be taken back with "Undo", and the message says what became of the date |
| The day of the question | Chosen with the first goal, the payday is proposed. In a short month it is the last day. A small sign on the Goals tab shows that something is asked. A reminder at 9 in the morning of that day is off at first and can be switched on |
| Colours, emoji and order | A new goal goes to the end of the list and gets the first colour no goal has yet. The emoji is proposed from the name |
| Wished month | The first question of a new goal. The answer is the smallest whole amount of rupees a month that is enough, with the freed money on the way and inside what is left. The form also says what it would be without freed money, what stays free, and when less is left in the next month. The other way round, amount first, is still there |
| Not possible | The app says so, names the earliest month, and takes it at a press |
| When a date slips | The amount stays, because an RD takes the same every month. The list says how many months after the wish it is. The page of the goal offers the amount that still reaches the month, or another date |
| Sliding a goal to another place | Works out the amounts of all goals with a wished month again and says so. "Undo" takes both back |
| Recurring payments to choose from | All that go out every month, whatever kind they are and however they are paid. The first six are shown, the others at a press. One belongs to one goal only |
| Closing a loan sooner | Three ways next to each other, each with its amount, the interest it saves and what the RD earns. An RD that is paid in once a year is paid in twelve months after it began, then the next one begins. An RD that runs until it covers the loan is paid in as soon as it does |
| When an RD is due | The app asks whether it was paid into the loan: "Yes", "Other amounts" or "Not yet", which asks again next month. A yes writes two entries in Money: back from the RD, and the extra payment |
| Charges of the bank | A bank can charge something for paying in early. The app does not know that and says so in the form |
| Money that is there today | The form shows what is free in the bank account, without what is set aside for other goals. No more than that can be chosen |
| Loans | Interest is the balance times the yearly rate, by twelve, on each due day, rounded to the paisa. At most 60 percent a year. An EMI that does not cover the interest never ends, and the app says so. A forecast looks 50 years ahead |
| A loan and its EMI in Money | Are one thing. A new amount or day in one place is the new one in the other. The last EMI is only as high as what is still owed, and nothing enters itself after it, also when the app was closed for months |
| Correcting an amount | What is owed or saved can be put right with the pencil on the page of the goal. For a loan and for money kept elsewhere the new amount is true from that day on, so questions from before it are not asked any more. For money in the bank account the difference is an entry of that day |
| "What if I add a little more each month?" | Tries out an amount with the new date, and for a loan the interest that is saved. Nothing changes until "Add ... every month from now on" is pressed |
| Money kept elsewhere | Entries "Saved for Car" and "Back from Car" in Money. They change the available balance and stand under "All" only: not in money in, not in money out, not in the chart |
| A saving goal that is reached | Can be put away once its money was used. For money kept elsewhere the app asks whether it was spent or came back. Its monthly amount goes on to the next goal either way |
| "Where the money goes" | Every month as a picture, one band for each goal, the highest on the list at the bottom. Its six colours were calculated so that any two can be told apart also by eyes that do not see red and green, and they have a contrast of at least 3 to 1 on the dark ground of all four skies. The same stands below it in words |
| The road | The goals as stops in the order they are reached, where the other pages have their days |
| "Every month" | The first block of the page: comes in, EMIs, other recurring payments, everyday spending and where that number is from, left for goals, what the goals need, and what is still free or missing |
| Rounding on the page | The list shows whole rupees, what is saved rounded down and what is owed rounded up. The page of a goal shows the paise. What is only worked out ahead, such as interest, is in whole rupees everywhere |
| Backup and update | Goals are in the backup. Entries of Steps 1 to 4 and the goals of the first version of Step 5 are kept by the update |

## 7f. Choices made while building Step 6

The owner was not asked about these one by one. They are listed in the Step 6 demo and can change if the owner asks.

| Area | What was built |
|---|---|
| "The day's thali" | The head of the page is a steel plate seen from above. The calories stand in its middle, a ring on its rim fills up to the target. Four bowls hold protein, carbohydrate, fat and fibre. A bowl fills up to its target. Without a target the four are compared with the fullest of them |
| The four parts of the day | Stand in their own skies as in Activity, each with its calories and its own "Add". On the tablet held sideways they are on the left and everything else is on the right. Held upright and on the phone it is one page |
| The day | Runs from Morning to the next Morning, so 1 am belongs to the Night before. Something added to an earlier day gets a time inside the chosen part |
| The two buttons | "Add food" finds by name or barcode number. "Camera" reads a barcode by itself and takes the photo of a meal |
| Finding a food | Indian and English names find the same food. The best match comes first. Between equal matches, foods of one's own come first, then imported recipes, then the built-in foods, then packets. The cooked dal comes before packets of dry dal and fried snacks, which have about three times the energy. Where a food is from stands below its name. What is often eaten at this time of the day is there before anything is typed, with its last amount, and is added with one press. The page stays open for the next food |
| Cups and pieces | Only offered when the food's own data says what a cup or a piece of it weighs. Another measure can be added once, for example "our small bowl, 150 g", and stays with that food |
| "Not measured" | Stands wherever the data has no value, never zero. A sum says how many of its foods were not measured for it, and that the real sum may be higher |
| Sums | Calories are rounded for each entry and then added, so the numbers on the page always add up. All other values are added exactly and rounded only when they are shown |
| Pressing a nutrient | Shows its target, which foods it came from with their share, what was not measured, and the last 14 days as columns. A column is hollow when something of that day was not measured |
| Targets | For any nutrient, as "at least" or "at most". They count from the day they are typed in, earlier days keep what they had. The app suggests no numbers |
| Labels | The numbers are for 100 g, 100 ml or one serving, in kcal or kJ, with salt or sodium. Impossible ones are asked about, for example more energy than pure fat has. A wrong digit in a barcode is noticed |
| A packaged product that is wrong | "My packet says something else" keeps the owner's numbers under the same barcode. They count from then on. What was eaten before keeps its values |
| Deleting a food of one's own | Can be taken back with "Undo". What was eaten of it stays with its values |
| Photos | Five guesses, and "Something else". A guess only opens the search with its name. The food and the amount are chosen by the owner. With several dishes, a box is drawn around one of them. Several foods can be added from one photo and share its small copy, which goes when the last of them is deleted |
| The camera | Is on only while its page is open and no photo is looked at, and is off while another app is in front. Someone who first refused the camera and then allows it in the settings of the device finds it on coming back. The model leaves the memory when the page is closed |
| The Indian recipe file | Its makers state no licence, so the app cannot contain it. The app shows the address of the file, and the owner brings it in once, from "Add food" or from Settings. Bringing it in again replaces the recipes, so nothing is there twice |
| Fried recipes | Count all the oil they are fried in. Recipes with more than 25 g of fat in 100 g say so |
| Weight | One number for a day. The curve shows a month, three months or a year, with the calories of the same days below it: a column for each day in a month, otherwise one for each week with its average for a day. Days without an entry are not counted in an average, and neither is today before it is over. Pressing a point or a column tells both. No advice, no ideal weight |
| What Windows has | No camera there. A picture is chosen from the files, and a barcode number is typed in |
| The library that runs the model | ONNX Runtime stays at version 1.28.0, because later official versions send data about their use. On Windows it can write events that Windows may collect. They are turned off before it starts, and every build checks that none is written |
| Rights of the app | The app may now ask for the camera. It still has no internet permission. Two rights that the camera library brings along, for shared storage and for the state of the network, are taken out, and every build checks that |

## 8. Superseded

| Old position | Replaced by |
|---|---|
| Plan status "waiting for approval" in the original attachment | Approved, commit `b22eaeb` |
| Backup import merges devices | D7, replace only |
| Card bill payment described only as a transfer | D2 |
| One single look for all devices | Look A on phone, Look B on tablet and Windows |
| Goals: an amount each month first, then the date. "Every month" compares only and moves no date | Section 4i, the month first, then the amount, from what is really left |
| Food: looking an unknown barcode up on the internet, and two other photo models | Section 4j, type it in from the label once, and the model `PE-Core-S-16-384` |
| "The original handwriting is always kept" | Removed in commit `bfab34a`. Open question 3 |
