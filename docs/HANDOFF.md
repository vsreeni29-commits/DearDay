# Handoff snapshot

**Date:** 1 January 2027
**Branch:** `claude/lucid-tesla-jgy7la`
**Inspected source revision:** `bffe9a7`. Commits after it change only these records and the device check
**Latest owner request (31 Dec 2026):** after testing the first version of Step 5 on the tablet: "there are some huge gaps in it". Goals has to work from the recurring payments and the real spending in Money, ask by which month and year something is wanted, and say how much to save each month for it. The whole request and the owner's four answers are in `docs/DECISIONS.md` section 4i
**Last completed action:** The corrections to Step 5 are built (`bffe9a7`) and the demo is shown again. The owner has not accepted Step 5 yet. The accepted Step 1 is the one from the full run of `23963ae`, the accepted Step 2 the one from the full run of `f42e640`, the accepted Step 3 is in `2aa9620` with its correction, the accepted Step 4 is `cb2f2c4`

## Where each step stands

| Step | Built | Tested | Demo shown | Owner accepted |
|---|---|---|---|---|
| 0 Design samples and preview | Yes | Automated, with a simulated pen | Yes | **Yes, 29 Dec 2026** |
| 1 Activity Tracker | Yes | Automated, all pass | Yes | **Yes, 30 Dec 2026** |
| 2 Time (PERT) | Yes | Automated, all pass | Yes, twice | **Yes, 30 Dec 2026** |
| 3 Reflections | Yes | Automated, all pass | Yes | **Yes, 31 Dec 2026**, with one correction. It is made and passed every check. The owner has not tried it yet |
| 4 Expense | Yes, with the three corrections and the chart with two columns | Automated, all pass | Yes, three times | **Yes, 31 Dec 2026** |
| 5 Goals | Yes, with the corrections of section 4i | Automated, all pass | Yes, twice | **No, waiting for the owner.** The first version `4a02092` was not accepted on 31 Dec 2026 |
| 6 and 7 | No | No | No | No |

The wrist fix on the Step 0 test page came after acceptance. It passed a simulated test and is in the private preview. Whether the owner has retried it on the tablet is unknown.

## Approval boundary

Step 5, Goals, is the only authorized scope. Not authorized: Step 6 or later, a public release, merging or force-pushing. The work of Step 5 may be committed and pushed to this branch without asking each time. That permission ends with Step 5

## Local only, not in Git

Nothing the app needs. Screenshots, the built browser preview and the Step 0 test page's source are in the session's temporary folder and can be made again with the commands below, except the test page's source. Its working build stays in the owner's private preview.

GitHub has one open pull request, number 1, opened from the owner's account. It is not to be merged without the owner's word. There are no releases or tags.

## Commands

Flutter 3.50.4 stable (Dart 3.14.4) is needed and is not part of the repository. Run these from the repository root.

| What | Command |
|---|---|
| Get packages | `flutter pub get --enforce-lockfile` |
| Check the code | `flutter analyze` |
| All tests | `flutter test`, about 6 minutes in two halves. Not more than 4 test processes at once here, the compiler runs out of memory |
| Screenshots | `flutter test -j 2 --dart-define=SHOTS=<folder> tool/shots` |
| Database code after a table change | `dart run build_runner build` |
| Browser preview with samples | `tool/build_preview.sh <folder>` |
| App icon files | `python3 tool/build_icons.py` |
| The parchment's pictures | `python3 tool/build_parchment.py` |
| Test APK, Windows build, device check | `.github/workflows/build.yml`, runs on every push to this branch. `tool/device_check.py` runs in five emulators: Android 16 and 10 phones, and the Android 16 tablet with the checks of Steps 1 to 3 (`tablet`), with Money (`money`) and with Goals (`goals`) |

Without the owner's signing key the APK is a separate app called "Dear Day Test" (`com.dearday.dear_day.test`). With the four `DEAR_DAY_KEY...` settings it becomes "Dear Day" (`com.dearday.dear_day`).

## Checks and results

| Revision | Check | Result |
|---|---|---|
| `bffe9a7`, the corrections to Step 5 | `flutter analyze` and all 1,478 tests here. New: what is left each month, everyday spending from Money, amounts for a wished month, the earliest possible month, the three ways to close a loan sooner, payments of Money tagged to goals, the order that works the amounts out again, the update from database versions 1 to 6, the RD's questions, every form at the tested screen sizes with normal and double text, and one story over two months from the first form to the closed loan (`test/screens/goals_path_test.dart`) | Pass. Tablet pictures held both ways and in the four skies looked at |
| Same | Browser preview used by touch at 1400 by 990, 990 by 1400 and phone size: the question answered, a little more tried out, a goal by a wished month, a loan with its EMI chosen from Money and closed sooner, the set-aside line in Money, no outside requests | Pass |
| `c6fc719`, same app code | GitHub, full run: tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator with the checks of Steps 1 to 3, with Money and with Goals. New for Goals: a payment of Money tagged as the EMI, a loan closed sooner with an RD, a month that is not possible, a card purchase that moves the car by two months, the questions of July and August, the EMI once on 5 July, a goal slid above another, the reminder shown at 9:00 on 1 August, the RD that closes the loan on 5 August and the EMI that stops with it | Pass |
| `a66b41c`, `8ce5a8d` and `bffe9a7` | Same | The app did it right. Two steps of the new check for Goals failed by a mistake of the check: its finger began on the card that reminds of a backup, and nothing scrolls from there. Everything else passed |
| `4a02092`, Step 5 with the keyboard correction | `flutter analyze` and all 1,351 tests here. New for Step 5: the forecast with savings, loans, freed money and the order of the list, the smallest amount for a wished date, loans and their EMIs in Money, the monthly question with all its answers and "Undo", what was really spent, the update from older data, every Goals page at the tested screen sizes with normal and double text, stars clear of the title, and the keyboard that stays away after choosing a day, a time or a month (3 of these 4 failed before) | Pass. Tablet pictures held both ways and in the four skies looked at |
| Same | Browser preview used by touch at 1400 by 990, 990 by 1400 and phone size: a question answered, "What if I add a little more?", a new goal, the loan form, the set-aside line in Money, no outside requests | Pass |
| Same | GitHub, full run: tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator with the checks of Steps 1 to 3, with Money and with Goals. New: a loan and a car goal with their dates, the tablet turned, the question answered on 1 July, the EMI entered once on 5 July, a goal slid above another, the reminder shown at 9:00 on 1 August | Pass |
| `de99b06`, before the keyboard correction | GitHub, the new check for Goals | Failed. The keyboard came back after choosing a day and covered the result of the loan form. The other four emulator checks, the tests, Windows and the APK passed |
| `cb2f2c4`, the chart with two columns | `flutter analyze` and all 1,146 tests here. New: the credit card on top of debit, both by the same measure as money in, their sum equal to money out above the list, no card bill counted twice, a month that turns from more in to more out while entries are made, money that came back, a very small part that can still be seen | Pass. Tablet pictures held both ways and in the four skies looked at |
| Same | Browser preview used by touch at 1400 by 990, 990 by 1400 and phone size, no outside requests | Pass |
| Same as the line above for `cb2f2c4` | GitHub, full run: tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways with the checks of Steps 1 to 3 and with the one for Money | Pass |
| `1e90129`, the green column | `flutter analyze` and all 1,144 tests here. New: the three columns by the same measure and in their order, the numbers below them, a column that grows with an income, a chart with income only, contrast of the three colours on every ground. The colours were also checked for eyes that do not see red and green | Pass. Tablet pictures held both ways and in the four skies looked at |
| Same | Browser preview used by touch at 1400 by 990, 990 by 1400 and phone size, no outside requests | Pass |
| Same | GitHub, full run: tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways with the checks of Steps 1 to 3 and with the one for Money | Pass |
| `2aa9620`, the corrections to Step 4 | `flutter analyze` and all 1,140 tests here. New: a card with one number only, the closing balances against random entries, the owner's example of 20 by card and 30 by debit, money in and out by hand and by sentence, the switch and its totals, 5,000 incomes put together at random, entries saved within one second, every form at 10 screen sizes with normal and double text, contrast in the four skies | Pass. Tablet pictures held both ways looked at, also at a larger display size |
| Same | Browser preview used by touch at 1400 by 990, 990 by 1400 and phone size: a card purchase and an income, each with its closing balance, the switch, the bill paid, a search, no outside requests | Pass |
| Same | GitHub, full run: tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways with the checks of Steps 1 to 3 and with the one for Money. New: a card set up with one number only and lowered by a spoken purchase, an income by sentence and by hand, the closing balances, the switch | Pass |
| `958fa80`, same app code as `f8cc04b` | GitHub, full run: tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways with the checks of Steps 1 to 3 and with the one for Money | Pass |
| `08bfbd1`, the correction to Step 3 | `flutter analyze` and all 647 tests here. New: a hand that taps, rests, presses long or slides between the words, at three tablet sizes and up to 12 seconds after the pen, two quick taps, a pen right below the cursor, moving the page after writing, a space behind the last word | Pass. 13 of the new tests failed before the change |
| Same | GitHub, full run: tests, Windows, APK, tablet emulator held both ways with a hand touching the page while the pen is with the keyboard | The app did it right both ways: the next word went behind the first, and two quick taps moved to a lower line. The check itself called that wrong, because it did not expect the empty lines below. The check is corrected and runs again with the next push |
| `4b85939`, the correction to Step 3 with the corrected check | GitHub, full run: tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways with a hand beside the pen | Pass |
| `f8cc04b`, answers kept when the page behind is built anew | `flutter analyze` and all 1,083 tests here. New: forms that stay open when saving fails, a sentence written with the keyboard open, dates, months, times and questions answered while the tablet is turned (6 of these 14 failed before) | Pass |
| Same | GitHub: tests, Windows and APK | Pass |
| Same | GitHub, tablet emulator with Android 16, the check for Money, held both ways | The app did all of it right: the first balances, sentences written sideways and upright, one from before the first balance, a sentence spoken to a pretended recogniser (asked for in Indian English and offline, a refused and an allowed microphone), and the salary exactly once on each of the next two paydays. Two steps were called wrong by mistakes of the check itself, which are corrected |
| `be34f97` | Browser preview used by touch at 1400 by 990, 990 by 1400 and phone size: a sentence written, checked and saved, the card bill paid, a search, another month, no outside requests | Pass |
| `8335513`, speech | GitHub: tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways with the checks of Steps 1 to 3 | Pass |
| Same | GitHub, tablet emulator with Android 16, the new check for Money | Failed. A sentence written with the tablet held sideways was lost (a fault of the app, corrected, see below). Two other steps failed by mistakes of the check itself, corrected too. The balances, a sentence held upright, and that Android offers speech on the device worked |
| `2500744`, the Money page | `flutter analyze` and all 1,057 tests here. New: 41 flows, every form at 10 screen sizes with normal and double text, contrast in the four skies, the update from database versions 1 to 4 | Pass. Tablet pictures held both ways looked at |
| Rules of Step 4, first commit after `51dfc1c` | `flutter analyze` and all 927 tests here. New: rupees written and read, balances and months against 20,000 random entries, repeats, the card bill and its reminder, search, about 160 sentences and 20,000 put together at random that must never be misread | Pass |
| `690b8ad` | `flutter analyze` and all 625 tests here. New for Step 3: ink, paper, time and undo rules, 400 random rounds with the eraser, the update from database versions 1 to 3, the pictures of the parchment without holes and with enough contrast at every size, writing by keyboard and pen, ink with pressure, the wrist before, during and after the pen, the eraser, undo of everything, saving that fails, leaving twice, turning the tablet, every Reflections page at 10 screen sizes with normal and double text | Pass. Tablet pictures held both ways looked at |
| `8566470`, same app code with the pen fix below | GitHub, full run: tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways. New: a reflection written on a lower line and drawn on, given a mood, the app stopped by force, everything found again and deleted. By pen on Android 16, by keyboard and finger on Android 10 | Pass |
| `191852c` and `4ca575e`, before the pen fix | Same | Failed on both Android 16 emulators: the text pen wrote nothing on a page opened right after the start of the app |
| Same | Browser preview used by touch and with a simulated pen at 1400 by 990, 990 by 1400 and phone size: a reflection written, drawn on, given a mood and closed, no outside requests | Pass |
| `f42e640` | `flutter analyze` and all 440 tests here. New for the corrections: the owner's example in minutes, 4,000 random days where nothing is lost, split or overlapping (120,000 more were tried once), starting now, all three answers when something is there, activities asked about and moved for one day, sliding with finger, pen and mouse, a press of 0.4 seconds, the page following at its edge, a touch that is broken off, nothing of the next day on a page, the update from database versions 1 and 2, room around the words of every button, and the window sizes tested as Windows | Pass. Tablet pictures held both ways looked at |
| Same | Browser preview used by touch at 1400 by 990, 990 by 1400 and phone size: a task slid above another, the question about an activity, a new task while something is on, no outside requests | Pass |
| `f42e640`, also `b75ad5b` and `181a7fa` before it | GitHub, full run: tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways. New: the question when now is taken, "Next free slot", and a real long press and slide, with a finger on both phones and with the pen on the Android 16 tablet | Pass |
| `9322914`, before the quicker lift | Same | Failed on the Android 16 phone: the slide did nothing, because the app waited 0.5 seconds and Android calls 0.4 a long press. The tablet's failure was the check itself, which had left a form open |
| `9b6ce3d` | `flutter analyze` and all 325 tests here: Step 1's own, the planning rules, the update of Step 1 data, every Time page at 10 screen sizes with normal and double text, dragging, ticking, midnight, leftovers, keyboard and pen in the minutes boxes, stars clear of the date | Pass. Pictures looked at |
| Same | Browser preview used at phone and tablet size: a task added, ticked and planned again, no outside requests | Pass |
| Same | GitHub, full run of `884c815` (same app code): tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways. New: two tasks get times one after the other and keep them after the app was closed, the pen writes in the minutes boxes, a finger gets number keys there. The run of `3374a73` before it passed too | Pass |
| `99e172e` | `flutter analyze` and all 134 tests here, 31 of them for the keyboard and the pen | Pass. The tablet case and the pen cases failed before the changes |
| `1a46952` | `flutter analyze` and all 165 tests here. New: a 7:5 tablet screen of 2800 by 1980 pixels at two display sizes held both ways, and no word cut in two on any tested screen, at normal and double text size | Pass. Pictures looked at |
| Same | Everything on GitHub (`23963ae`): 165 tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways with 16 pen strokes | Pass |
| Same | Owner's tablet, OxygenOS 16 | Accepted by the owner on 30 Dec 2026: "The stylus thing or the keyboard thing, everything you have covered it". No separate results were given for reminders, battery or Windows |
| `7097bee`, before the change | GitHub, Android emulators with a pretend keyboard from `tool/pen_keyboard` | Fails as the owner described. Android 10: no field visible above the keyboard at tablet size. Android 16: pen strokes did not become text at phone or tablet size |
| `f9f65db` and `1054114`, first version of the change | Same, plus a tablet emulator held both ways | Keyboard: pass everywhere. Pen: passes on the phone emulator at phone size. At tablet size one run failed and one passed. On the tablet emulator 3 of 4 strokes became text. The fourth lasted 120 ms and ended before Android was ready |
| `275236f`, before the faster pen start | Same, with eight strokes of 400 to 80 ms | No stroke lost this time, but Android waited up to 435 ms before the pen could write |
| `99e172e`, after it | Same | All 16 strokes became text, after 10 to 37 ms. Two other steps failed for reasons outside the change: the check missed a message that shows for 4 seconds (the backup had come back), and Flutter logged a known drawing bug |
| `5b8fd61` | Everything again, with those two checks corrected | Pass: all 134 tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways. All 16 pen strokes became text, after 10 to 35 ms |
| `ad0af51` | `flutter analyze` and all 103 tests, here (app code of `b8ea0f8`, unchanged since) and on GitHub | Pass |
| Same | Six screen sizes at normal and double text: no overflow, buttons at least 48 dp, spoken labels, text contrast | Pass |
| Same | GitHub: test APK built, no internet permission, no cloud backup | Pass |
| Same | GitHub, Android 16 and Android 10 emulators, `tool/device_check.py`, 12 steps: starts empty, saving, reminder on time while closed, none for a finished activity, back after three forced stops, backup saved and brought back, reminder after a normal restart and after a sudden power cut, tablet size, no crash | Pass |
| Same | GitHub, Windows: builds, opens twice, keeps its data, keeps and removes reminders | Pass |
| `a5db095` | Browser preview opened and used at phone and tablet size, no outside requests | Pass |
| Same | Owner's own device | Tested by the owner on 29 Dec 2026: two problems, both listed above, the rest liked. Results for reminders, battery and Windows were not given |
| Step 0 material, not in Git | Text contrast of every checked colour pair | All at least 4.5 to 1 |
| Same | 12 artboards for overflow and fonts | Pass |
| Same | Test page at phone and tablet size with a simulated pen | Pass |
| Same | Wrist lands first, slides while writing, rests afterwards (simulated) | Pass: no wrist marks, pen kept, finger works when no pen is used |
| Same | Owner's tablet: page opens, stylus pressure changes thickness | Confirmed by the owner |
| Arithmetic only | PERT 20, 30, 70 minutes | 35 minutes |
| Arithmetic only | Goal example in the plan | November 2029, or December 2030 without the freed EMI |

## Known problems

- Open, phone only, since Step 1: a message such as "Saved. ... Undo" lies over the tabs at the bottom for up to 8 seconds, or until it is slid away. The tablet is not affected. Moving the tabs out of the page would also change how the page moves with the keyboard, so it was left as it is.
- Found and corrected in the corrections to Step 5: on the day a loan was paid back, "Every month" still took its EMI off although that money already counted for the next goal, and said that something was missing (`eachMonth` in `link.dart`).
- Found and corrected in the corrections to Step 5: before Money knew a full month, the forms counted everyday spending as nothing. They ask for a rough amount now (`GoalForm` in `fields.dart`).
- Found and corrected with it: with one goal left, the list said that freed money goes to the next one to be added, although this goal was getting it.
- A bank's charge for paying a loan back early is not known to the app and not counted. The form says so.
- Found and corrected in Step 5: a message at the bottom of the page could lie over the Save button of a form that was opened right after it, in every module, and Save then did nothing. Opening a form or a sheet puts the old message away now (`openPanel` and `openSheet` in `controls.dart`).
- Found by the emulator check and corrected in Step 5: after choosing a day, a time or a month the keyboard came back and lay over the rest of the form, in every module. The pickers put it away for good now (`endTyping` in `controls.dart`). Call that in any new picker.
- Found and corrected in Step 5: with five tabs, "Activity" was cut in two on a small phone with double text.
- Found and corrected in Step 2: Activity and Time listened to the database with the same words, and the database library then gave both one shared signal, so an open page could miss its own changes. Each now names its tables (`AppDatabase.onChange`). Use that for every new module.
- Found and corrected in the corrections to Step 2: on Windows, Flutter made buttons 40 to 44 high, below the 48 the project requires, also in Step 1. The tests missed it because the app keeps its look between the tests of one file. Windows sizes now have files of their own.
- Found and corrected in Step 3: Android lets a pen write only in the view that has its attention, and Flutter asks for that only when it raises the keyboard. `MainActivity` now asks for it whenever the app's window comes to the front.
- Found and corrected after the owner's test of Step 3, two causes of a cursor that jumps to other lines: (1) from the first stroke until the writing ends, 10 seconds without the pen by default, Android gives the pen to the keyboard app only, while hands still reach the app, so the app thought the pen was gone (`HandsOff`, `PenFirst.near`). (2) After a pause of 0.9 seconds the page removed the space behind the last word, and the cursor behind it landed on the next line (`fillPage`).
- Found and corrected in Step 3: pressing a button twice before its page had closed also closed what lay under it and left an empty screen, on the writing page and on Step 2's form for unfinished tasks. Any new button that saves and then closes needs the same guard.
- Found and corrected in Step 3: the side menu did not fit above the open keyboard on the tablet once it had three entries. It scrolls now.
- Found and corrected in Step 4: closing the page while listening left the microphone on until the next sound, because an `async*` stream stops only at its next event (`DeviceSpeech.listen`). And a search field inside a lazy list lost its words when it was scrolled away (`_block` in `money_home.dart`).
- Found by the emulator check and corrected in Step 4: an answer was lost without a word when the page behind the question was built anew meanwhile, because its button was gone. The open keyboard does that on the tablet held sideways, turning the tablet does it too. A written sentence in Money, a chosen date at the top of Activity and Reflect, and the time for a new reflection were affected. Go on with `lasting(context)` from `controls.dart` after a question, and read what is needed from `ref` before it. `test/screens/turned_test.dart` guards it.
- Found by the owner and corrected in Step 4: the card's balance did not move when only its limit was written at the start, because "nothing written" was not taken as "nothing owed" (`balancesOn`). No test had tried that.
- Found and corrected with it: two entries saved within the same second had no fixed order, so their closing balances could swap. They follow the order of saving now (`MoneyStore`).
- Android's own source and its shell commands for speech could not be read from here. The emulator check uses a pretend recogniser (`tool/pen_keyboard/PretendEar.java`). Whether the owner's tablet has speech that works without internet is only known after trying it there.
- The cloud session cannot download the ready-made SQLite engine (403) and has no Android emulator. Tests there use the system SQLite. The real APK and Windows app are built and tried out by GitHub Actions.
- The cloud session's network does not allow the address GitHub serves finished files from, so the pictures taken on the emulators have not been looked at. The written results in the logs have.
- By its published source, Android 10 saves which apps are used about every 20 minutes and at a normal shutdown. In one emulator run the power was cut before the first save after installing, and it held a reminder back. After a normal restart it did not. Android 16 never did. Opening the app should release the reminder, which was not tried.
- Each test APK may carry a different test signature. Remove the old "Dear Day Test" before installing a newer one, which deletes its entries.
- Commits `6ce71c7`, `b22eaeb` and `bfab34a` carry a session link in their messages. Removing it would mean rewriting published history, which is not allowed.
- Flutter 3.50.4 can leave out a letter for one frame while a page slides (flutter/flutter issue 196978, open). Seen once in five Android 10 runs. The device check reports it and does not fail for it.
- A pen stroke that ends before Android is ready to write is lost. That is how Android works, in every app. Pen gestures such as scribbling out a word are not supported by Flutter yet (flutter/flutter issue 156018).

## Pending questions

1. **Does the owner accept Step 5, Goals, with its corrections?** Asked with the demo of 1 January 2027
2. Later: the signing key (deferred), in `docs/DECISIONS.md` section 6.

## Next permitted action

**Stop and wait for the owner's answer to question 1. Correct what the owner finds in Step 5. Do not start Step 6, Food, before the owner's explicit acceptance.**

## Text to paste into a new session

`Resume Dear Day. Repository vsreeni29-commits/DearDay, branch claude/lucid-tesla-jgy7la, latest revision. Read CLAUDE.md and follow its resume procedure.`
