# Handoff snapshot

**Date:** 29 December 2026
**Branch:** `claude/lucid-tesla-jgy7la`
**Inspected source revision:** `1a46952`
**Latest owner request:** after testing Step 1 on their own device: keep what is typed above the on-screen keyboard, and let the stylus write in every place that can be typed in, turned into ordinary text. "Remaining everything, I like it"
**Last completed action:** the new version was given to the owner on 29 December 2026: test APK and Windows app from the full run of `23963ae` (same app code as `1a46952`), two pictures, the updated private preview and a checklist. It has the two changes they asked for, and names are no longer cut in two on an upright tablet.

## Where each step stands

| Step | Built | Tested | Demo shown | Owner accepted |
|---|---|---|---|---|
| 0 Design samples and preview | Yes | Automated, with a simulated pen | Yes | **Yes, 29 Dec 2026** |
| 1 Activity Tracker | Yes, with the two changes the owner asked for | Automated, all pass. Real pen and handwriting: only the owner can | First version and changed version | **No. Waiting for the owner** |
| 2 to 7 | No | No | No | No |

The wrist fix on the Step 0 test page came after acceptance. It passed a simulated test and is in the private preview. Whether the owner has retried it on the tablet is unknown.

## Approval boundary

Step 1 is the only authorized scope, including pushing Step 1 work to this branch. Not authorized: Step 2 or later, a public release, merging or force-pushing.

## Local only, not in Git

Nothing the app needs. Screenshots, the built browser preview and the Step 0 test page's source are in the session's temporary folder and can be made again with the commands below, except the test page's source. Its working build stays in the owner's private preview.

GitHub has one open pull request, number 1, opened from the owner's account. It is not to be merged without the owner's word. There are no releases or tags.

## Commands

Flutter 3.50.4 stable (Dart 3.14.4) is needed and is not part of the repository. Run these from the repository root.

| What | Command |
|---|---|
| Get packages | `flutter pub get --enforce-lockfile` |
| Check the code | `flutter analyze` |
| All tests | `flutter test` |
| Screenshots | `flutter test -j 2 --dart-define=SHOTS=<folder> tool/shots` |
| Database code after a table change | `dart run build_runner build` |
| Browser preview with samples | `tool/build_preview.sh <folder>` |
| App icon files | `python3 tool/build_icons.py` |
| Test APK, Windows build, device check | `.github/workflows/build.yml`, runs on every push to this branch |

Without the owner's signing key the APK is a separate app called "Dear Day Test" (`com.dearday.dear_day.test`). With the four `DEAR_DAY_KEY...` settings it becomes "Dear Day" (`com.dearday.dear_day`).

## Checks and results

| Revision | Check | Result |
|---|---|---|
| `99e172e` | `flutter analyze` and all 134 tests here, 31 of them for the keyboard and the pen | Pass. The tablet case and the pen cases failed before the changes |
| `1a46952` | `flutter analyze` and all 165 tests here. New: a 7:5 tablet screen of 2800 by 1980 pixels at two display sizes held both ways, and no word cut in two on any tested screen, at normal and double text size | Pass. Pictures looked at |
| Same | Everything on GitHub (`23963ae`): 165 tests, Windows, APK, phone emulators with Android 16 and 10, tablet emulator held both ways with 16 pen strokes | Pass |
| Same | Real pen with the owner's own keyboard app, on the owner's tablet | **Not tested. Only the owner can** |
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

- The cloud session cannot download the ready-made SQLite engine (403) and has no Android emulator. Tests there use the system SQLite. The real APK and Windows app are built and tried out by GitHub Actions.
- The cloud session's network does not allow the address GitHub serves finished files from, so the pictures taken on the emulators have not been looked at. The written results in the logs have.
- By its published source, Android 10 saves which apps are used about every 20 minutes and at a normal shutdown. In one emulator run the power was cut before the first save after installing, and it held a reminder back. After a normal restart it did not. Android 16 never did. Opening the app should release the reminder, which was not tried.
- Each test APK may carry a different test signature. Remove the old "Dear Day Test" before installing a newer one, which deletes its entries.
- Commits `6ce71c7`, `b22eaeb` and `bfab34a` carry a session link in their messages. Removing it would mean rewriting published history, which is not allowed.
- Flutter 3.50.4 can leave out a letter for one frame while a page slides (flutter/flutter issue 196978, open). Seen once in five Android 10 runs. The device check reports it and does not fail for it.
- A pen stroke that ends before Android is ready to write is lost. That is how Android works, in every app. Pen gestures such as scribbling out a word are not supported by Flutter yet (flutter/flutter issue 156018).

## Pending questions

1. After the owner has tried the two changes: do they accept Step 1? "Remaining everything, I like it" came together with a change request, so it is not recorded as acceptance.
2. Later: the signing key (deferred), and the handwriting questions for the writing pages of Step 3. Both are in `docs/DECISIONS.md` section 6.

## Next permitted action

**Wait for the owner's test of the changed version and their explicit acceptance of Step 1. Fix what they report in Step 1. Do not start Step 2.**
