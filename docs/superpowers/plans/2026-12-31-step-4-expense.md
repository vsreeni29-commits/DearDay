# Step 4: Expense implementation plan

**Goal:** one bank account and one credit card, always right to the paisa: what is there, what is owed, what was spent and with which of the two, entered by speaking, by a written sentence or by a form, with salary, EMIs, rent and subscriptions entering themselves. On the tablet first, and working on the phone and Windows.

**Spec:** `docs/superpowers/specs/2026-12-29-dear-day-design.md`, Module 4. Owner's choices: `docs/DECISIONS.md` D2 to D5, D8 and section 4f.

**Architecture:** rules in plain Dart (`lib/money/rules/`), three new tables, a store that is the only code touching them (`lib/money/store.dart`), and screens on top. Balances are never stored. They are always added up from the entries, so they cannot drift apart from the list. Speech becomes text in a small piece of Kotlin that only ever asks Android for its on-device recogniser, and one rule turns a sentence into a draft, however it was entered.

**Gate:** stop after the demo. Only the owner's acceptance ends Step 4.

## Rules every task follows

- Tests for rules come first. `flutter analyze` and every earlier test pass before each commit.
- Money is a whole number of paise everywhere. No decimals are ever calculated with.
- Touch targets at least 48 dp, layouts survive 2x text, contrast at least 4.5 to 1, no word cut in two.
- The app still has no internet permission. The only new permission is the microphone, asked for when "Speak" is pressed for the first time. `tool/check_apk.py` allows it and nothing else.
- A button that saves and then closes is guarded against a double press.
- No real financial records, private links or session IDs in code, tests or commit messages.

## What an entry does

| Kind | Bank balance | Owed on the card | Spent in the month |
|---|---|---|---|
| Spent, debit | minus | | debit |
| Spent, credit card | | plus | credit |
| Money in, such as salary | plus | | |
| Money back, debit | plus | | debit, minus |
| Money back, credit card | | minus | credit, minus |
| Card bill paid | minus | minus | counts in debit use, never in all spending |

- Available balance = what was there at the start + everything after it.
- Available credit = limit - owed.
- **Debit use** of a month = spent by debit + card bills paid. **Credit use** = spent by card. **All spending** = spent by debit + spent by card, so a purchase and the later bill are never added together.
- An entry dated before the day the owner began counts in its month, not in the balances, because the first balance already contains it.
- A date is the calendar date, also after midnight, as on a bank statement. A month is the calendar month.
- Cash taken out is one entry of the kind "Spent, debit" in the category Cash. A sentence that says "by cash" is told that it was counted already.

## What repeats

- Name, category, amount, debit or credit card, day of the month, every 1, 3, 6 or 12 months, an optional last date, and whether the amount changes each time. Salary is one of them, as money in.
- Day 29, 30 or 31 in a shorter month means its last day.
- **Entered once:** each repeat has one place per month (`repeat`, `period`), kept in the database as unique. It stays used after its entry was changed, moved or deleted, so nothing enters twice, however often the app opens and whatever is edited later.
- On opening, and when the day changes while open, everything due up to today is entered on its own date.
- A changing amount is not entered. It waits at the top with the last amount filled in: "Paid" or "Not this time".
- Changing a repeat never changes past entries. After its day was changed, only dates from that day on count.

## The card bill

- The due day is entered once. The next bill is due on the next such date after the last bill payment.
- Reminder 3 days before at 9:00 am with what is owed, only when something is owed. It is set again whenever the amount changes.
- "I paid the bill" opens the form with what is owed filled in.

## Speaking and sentences

- `Speak` listens on the device only (`SpeechRecognizer.createOnDeviceSpeechRecognizer`, Indian English). It never falls back to another recogniser. When the tablet cannot do it, the app says so. Where Android offers the offline package, a button asks Android to get it.
- The same line can be typed or written with the stylus: "250 for lunch at 1 pm by credit card".
- The rule finds: amount (digits, "1,250.50", "2k", "1.5 lakh", number words), what for, category, day ("yesterday", "last Monday", "on 3 December"), time ("1 pm", "half past two", "this morning"), debit or credit (also "UPI", "debit card", "visa card" is unclear and asked), and the kind ("salary came", "got back", "paid the card bill", "took out").
- A card shows everything for a check. What was not said is marked and has to be chosen. Without a day and time it is now, and that is shown too. Nothing is saved before "Save".

## The page

- **Tablet held sideways:** left, the available balance, large, the card with a bar of what is used, and debit against credit use of the last six months. Right, what waits, then the entries of the month by day, with search and filter. "Speak" and "Add" at the top, the months at the bottom, in the same places as on the other pages.
- **Tablet upright and phone:** the same from top to bottom on one page.
- Filter: words, dates, smallest and largest amount, categories, debit or credit, kind. The sum of what is shown stands above the list. With a filter on, the list is not limited to the month.
- **First time:** the page asks for the bank balance, the card's limit, what is owed, its due day, and salary with payday. Everything can be left out and changed later.

## Data (database version 5)

| Table | Holds |
|---|---|
| `money_entries` | Day, minute, kind, amount, side, category, what for, the repeat it came from |
| `money_repeats` | Name, category, kind, amount, side, day of the month, every how many months, first and last day, whether the amount changes |
| `money_dues` | Repeat and period, unique, and whether it was entered or left out |

The first balances, the limit, the due day and own categories are settings.

## Tasks

- [x] **1. Rules of money** (`lib/money/rules/`): `money.dart` (writing and reading rupees with Indian commas), `ledger.dart` (entries, balances, month totals), `repeats.dart` (due dates, periods, next bill), `search.dart` (filter). Tests: the table above, D2's example, 20,000 random entries against a slow and simple count, short months, leap years, a changed payday, months without opening the app.
- [x] **2. Sentences** (`sentence.dart`): tests with at least 150 spoken and written sentences, and random ones that must never be misread in silence: whatever is unclear is left open.
- [x] **3. Storage** (`database.dart`, `lib/money/store.dart`, `backup.dart`): tables, version 5, update from versions 1 to 4, a kept version 5 file. Tests: entering twice at the same moment, deleting what entered itself, undo, backup and back.
- [x] **4. The Expense page and its forms**, tablet first.
- [x] **5. What repeats, what waits, the card bill and its reminder.**
- [x] **6. Speech** (`Speech.kt`, `lib/money/speech.dart`): listening, partial words, errors, no package, no permission. Windows and older Androids show only the written line.
- [x] **7. Screen tests** at every size of the earlier steps, at normal and 2x text, plus flows by finger, stylus and keyboard.
- [x] **8. GitHub Actions:** the emulator check sets the page up, enters by a sentence, stops the app by force, moves the clock past a payday twice, and finds one salary each and the right balance.
- [x] **9. Demo:** tablet pictures held both ways, private preview, test APK, checklist. Stop.

## Cases most likely to hurt a person

1. A salary or an EMI enters twice, or not at all after weeks without opening the app.
2. The card bill is counted as new spending on top of the purchases it pays.
3. A spoken "1250" becomes 1,200 and 50, or "fifteen" becomes fifty, and nobody sees it. The amount is the largest thing on the card.
4. The update from Step 3 loses or changes entries. It must not touch them.
5. Changing or deleting an old entry leaves a wrong balance. Balances are added up anew every time.
