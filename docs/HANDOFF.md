# Handoff snapshot

**Date:** 29 December 2026
**Branch:** `claude/lucid-tesla-jgy7la`
**Inspected source revision:** `ad0af51`
**Latest owner request:** proceed with Step 1, never assume, and say so when context has been lost
**Last completed action:** Step 1 is built and passes its automated checks, and the demo was given to the owner: screenshots, a private browser preview, the test APK, the Windows app and a device checklist.

## Where each step stands

| Step | Built | Tested | Demo shown | Owner accepted |
|---|---|---|---|---|
| 0 Design samples and preview | Yes | Automated, with a simulated pen | Yes | **Yes, 29 Dec 2026** |
| 1 Activity Tracker | Yes | Automated, on Android 16 and Android 10 emulators and on Windows | Yes, 29 Dec 2026 | **No. Waiting for the owner** |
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
| `ad0af51` | `flutter analyze` and all 103 tests, here (app code of `b8ea0f8`, unchanged since) and on GitHub | Pass |
| Same | Six screen sizes at normal and double text: no overflow, buttons at least 48 dp, spoken labels, text contrast | Pass |
| Same | GitHub: test APK built, no internet permission, no cloud backup | Pass |
| Same | GitHub, Android 16 and Android 10 emulators, `tool/device_check.py`, 12 steps: starts empty, saving, reminder on time while closed, none for a finished activity, back after three forced stops, backup saved and brought back, reminder after a normal restart and after a sudden power cut, tablet size, no crash | Pass |
| Same | GitHub, Windows: builds, opens twice, keeps its data, keeps and removes reminders | Pass |
| `a5db095` | Browser preview opened and used at phone and tablet size, no outside requests | Pass |
| Same | Real phone, tablet, stylus, battery, Windows reminder on screen | **Not tested. Only the owner can** |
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

## Pending questions

1. Does the owner accept Step 1? The choices in `docs/DECISIONS.md` section 7 were made without asking and are part of that review.
2. Later: the signing key (deferred), and the handwriting questions before Step 3. Both are in `docs/DECISIONS.md` section 6.

## Next permitted action

**Wait for the owner's explicit acceptance of Step 1. Fix what the owner reports, with a test for each bug. Do not start Step 2.**
