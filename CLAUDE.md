# Dear Day

A bright, private, on-device app for planning the day, reflecting, tracking money and goals, and logging food. Android phone, Android tablet with stylus, and Windows. Built with Flutter, Riverpod and Drift/SQLite.

**Main device:** the owner's OnePlus Pad Go 2 tablet with stylus, on OxygenOS 16 (Android 16). Build and check every step for it first: 12.1 inch, 2800 by 1980 pixels, 7:5, held both ways. Do not ask for the model or version again. The phone and Windows versions keep working through automatic tests, and the owner does not need to review them.

Current state, imported on every start:

@docs/HANDOFF.md

## Reading order

1. The handoff above.
2. `docs/DECISIONS.md`: approvals, the eight confirmed answers, the choices for each step, open questions.
3. `docs/superpowers/specs/2026-12-29-dear-day-design.md`: the approved specification. Read the section for the active step.

Records can be out of date. Compare them with Git and the files before acting. A newer explicit decision by the owner wins, in its own scope only.

## Approval gates

- One step at a time. Only the owner's explicit acceptance of a step opens the next one. Never infer acceptance from silence, a reset, "continue", a demo or passing checks.
- The plan, D1 to D8 and Steps 0 to 6 are approved. Do not ask for them again.
- Ask before committing or pushing, before any release, and before anything destructive. Never force-push, merge, reset, stash or wipe the owner's work.
- Do not guess. Ask short multiple-choice questions, only for real gaps.
- When earlier context was summarized or a new session starts, tell the owner, say what is missing or uncertain, and give them the resume text to paste. It is kept at the end of the handoff.

## Building rules

- Write rule tests first. Run the relevant checks and every earlier step's tests. Add a test for each reported bug.
- For each step show tablet screenshots held both ways, a private preview with sample data, a test APK and a device checklist. Say what was tested automatically and what only the owner can test: stylus feel, speech, reminders, installing, battery.
- Keep calculation rules free of screens and database code. Modules use small interfaces and never read each other's tables. Records have permanent IDs and edit times. Database migrations are versioned and tested.
- Money is in whole paise. Text is English.
- The chart in Money has two columns for every month: money in (green) and money out (debit in blue, with the credit card in red on top). The owner chose this on 31 December 2026. Details in `docs/DECISIONS.md` section 4g.
- Goals answers one question: how much must be saved each month to reach something by the month and year the owner chooses. It works from what is really left after EMIs, all recurring payments and real spending in Money, by priority. Recurring payments of Money are offered in Goals to be tagged. When more is spent, the dates move later by themselves. The owner asked for this on 31 December 2026. Details in `docs/DECISIONS.md` section 4i.
- Food: the day is divided into Morning, Afternoon, Evening and Night. Photos are recognised on the device by PE-Core-S. Packaged products are built in, an unknown barcode is typed from the label once, and the app stays without internet permission. Body weight and waist are kept with a curve. A missing nutrient is "not measured", never zero. Chosen by the owner on 1 January 2027. Details in `docs/DECISIONS.md` section 4j.
- Food targets: the app works them out from weight, height, age, lifestyle, goal and pace, Indian table first, and says how much of each is fulfilled. An own number that is typed in always wins. New targets after a new weight only with the owner's yes. Small amounts are written "mcg". Asked for by the owner on 2 January 2027. Details in `docs/DECISIONS.md` section 4k.
- Step 7, the links: tasks of Time stand among the activities by themselves and count, as one and the same task. Food logged from a meal ticks the meal, with "Undo". The signing key is made here and stored by the owner, never in the repository. A release needs its own yes. Chosen by the owner on 2 January 2027. Details in `docs/DECISIONS.md` section 4l and `docs/superpowers/plans/2027-01-02-step-7-connecting.md`.
- System text scaling, touch targets of at least 48 dp, WCAG AA contrast in every theme. Everything that can be pressed is a `Press`, and a field without a label of its own is `Named` (`lib/app/press.dart`), so a screen reader says what it is.
- Everything stays on the device. No account, server, cloud sync or paid service. Flag anything that could send personal data before enabling it.
- No polling, permanent background service, location tracking or endless animation.

## Public repository

Never commit personal details, raw conversations, real financial or journal records, private links, session IDs, device backups, signing files or credentials, and keep them out of commit messages too. Use made-up examples. Keep the Indian Nutrient Databank recipe file out.

## Verified commands

Run on 29 December 2026 with Flutter 3.50.4 from the repository root:

- `flutter analyze` checks the code.
- `tool/get_onnx.sh` gets the library for the photo model's tests, once.
- `flutter test` runs all tests. With Step 6 that takes about 10 minutes, so run it in two halves at once.
- `tool/build_preview.sh <folder>` builds the browser preview with sample entries.

More commands are in the handoff.

## Keeping the records fresh

The owner asked twice for this: the latest change always goes into the documents, so nothing is lost when a conversation is shortened. Refresh the relevant records after every significant decision, correction, code change, test, demo or blocker, and before a planned pause or compaction. Do not wait for a context warning. Update entries in place.

**"Checkpoint Dear Day"**: check for interrupted operations before retrying them. Refresh the records. Review the diff, unrelated staged changes and outgoing commits. Ask once before committing and pushing unless that is already authorized, and publish only the reviewed files on the confirmed branch. Verify the remote commit and read the records back. Check that the state can be rebuilt from the saved files and Git alone. Then stop.

**"Resume Dear Day"**: read this file, the handoff, the relevant decisions and the specification. Compare them with Git and the actual workspace. Briefly report the active step, last approval, changes since the checkpoint, pending question and next permitted action. Continue within the approved scope. If the owner's acceptance is pending, restore that demo or question and stop. If files are missing, recover what can be verified and ask only about the missing piece. Never infer a release or destructive action from an old note.

## Compact Instructions

When compacting, keep: the branch, the inspected revision, the active step, what is authorized, open questions, unsaved changes, failed checks, the paths of the three records, and the next permitted action. After compaction, read the records again and check the working tree before acting.
