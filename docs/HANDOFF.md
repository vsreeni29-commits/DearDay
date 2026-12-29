# Handoff snapshot

**Date:** 29 December 2026
**Branch:** `claude/lucid-tesla-jgy7la`
**Inspected source revision:** `6494786` plus the Android, Windows and GitHub Actions setup that was pushed after it
**Latest owner request:** proceed with Step 1, never assume, and say so when context has been lost
**Last completed action:** all Step 1 screens and their tests are written and pushed. The Android and Windows setup and the GitHub Actions workflow are being tried out.

## Where each step stands

| Step | Built | Tested | Demo shown | Owner accepted |
|---|---|---|---|---|
| 0 Design samples and preview | Yes | Automated, with a simulated pen | Yes | **Yes, 29 Dec 2026** |
| 1 Activity Tracker | **In progress.** Tick marks in the Step 1 plan show what is done | See the plan | No | No |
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
| `bfab34a` plus the local starter project | `flutter analyze --no-pub` | No issues found |
| Same | Unit, widget, APK and Windows builds | Not run. No tests or workflows exist |
| Step 0 material, not in Git | Text contrast of every checked colour pair | All at least 4.5 to 1 |
| Same | 12 artboards for overflow and fonts | Pass |
| Same | Test page at phone and tablet size with a simulated pen | Pass |
| Same | Wrist lands first, slides while writing, rests afterwards (simulated) | Pass: no wrist marks, pen kept, finger works when no pen is used |
| Same | Owner's tablet: page opens, stylus pressure changes thickness | Confirmed by the owner |
| Arithmetic only | PERT 20, 30, 70 minutes | 35 minutes |
| Arithmetic only | Goal example in the plan | November 2029, or December 2030 without the freed EMI |

## Known problems

- In the cloud session, GitHub refused the page the `sqlite3` package downloads its ready-made engine from (403). Builds and tests there may need another route. The idea in `docs/DECISIONS.md` section 7 is untested.
- No local Android emulator was possible in the cloud session, so an APK has never been built or run.
- Commits `6ce71c7`, `b22eaeb` and `bfab34a` carry a session link in their messages. Removing it would mean rewriting published history, which is not allowed.

## Pending questions

None block Step 1. The signing key was deferred by the owner. The handwriting questions are needed before Step 3. All are in `docs/DECISIONS.md` section 6.

## Next permitted action

**Continue the first unticked task in the Step 1 plan. Stop after the Step 1 demo and wait for the owner's acceptance.**
