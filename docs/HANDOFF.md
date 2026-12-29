# Handoff snapshot

**Date:** 29 December 2026
**Branch:** `claude/lucid-tesla-jgy7la`
**Inspected source revision:** `bfab34abab387bdcf6d268578f494cd9083f5ed6`, identical to GitHub when checked
**Latest owner request:** save the project context and make it recoverable, then stop
**Last completed action:** `CLAUDE.md`, `docs/DECISIONS.md` and this file were written. Before that, eight Step 1 questions were answered and an empty Flutter starter project was generated.

These three files were uncommitted when written, waiting for the owner's permission to commit and push. If you are reading them on GitHub, that permission was given.

## Where each step stands

| Step | Built | Tested | Demo shown | Owner accepted |
|---|---|---|---|---|
| 0 Design samples and preview | Yes | Automated, with a simulated pen | Yes | **Yes, 29 Dec 2026** |
| 1 Activity Tracker | **No.** Empty starter project only | No tests exist | No | No |
| 2 to 7 | No | No | No | No |

The wrist fix on the Step 0 test page came after acceptance. It passed a simulated test and is in the private preview. Whether the owner has retried it on the tablet is unknown.

## Approval boundary

Step 1 is the only authorized scope. Not authorized: Step 2 or later, a public release, merging, or a Git push without asking.

## Local only, not in Git

| What | Purpose | If lost |
|---|---|---|
| `.gitignore`, `.metadata`, `analysis_options.yaml`, `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `android/`, `web/`, `windows/` | Unmodified output of the Flutter project generator plus dependency entries. `lib/main.dart` only shows "Hello World!" | Recreate with the commands below |
| Design generator, screenshots and the test page's source, in the session's temporary folder | Step 0 material | Artboards survive in the owner's private artifact, values are in `docs/DECISIONS.md` section 5. The test page's source would be gone, but its working build stays in the private preview |

Nothing is staged or stashed, and there are no unpushed commits. GitHub has no pull requests, releases, tags or workflows, and no build has run there.

## Commands

Flutter 3.50.4 stable (Dart 3.14.4) is needed and is not part of the repository.

Recreate the starter project, from the repository root:

```bash
flutter create --org com.dearday --project-name dear_day --platforms=android,windows,web --empty .
flutter pub add drift drift_flutter sqlite3 flutter_riverpod material_ui flutter_local_notifications timezone flutter_timezone path_provider path file_picker share_plus archive dev:drift_dev dev:build_runner
```

Versions this resolved: drift 2.36.0, drift_flutter 0.3.1, sqlite3 3.9.4, flutter_riverpod 3.5.0, material_ui 1.14.0, flutter_local_notifications 23.2.0, timezone 0.11.2, flutter_timezone 5.1.1, file_picker 13.6.3, share_plus 13.3.1, archive 4.8.3.

**Browser preview that worked in Step 0:** `flutter build web --release --no-web-resources-cdn`, with text and emoji fonts bundled, the URL strategy switched off and no service worker, saved as a private page. It has not been run on the starter project.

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

Questions 1 to 4 in `docs/DECISIONS.md` section 6 are needed for Step 1. Questions 5 and 6 are needed before Step 3.

## Next permitted action

**Ask the owner open questions 1 to 4 as multiple-choice questions, then stop until they are answered.**
Do not write Step 1 app code before that.
