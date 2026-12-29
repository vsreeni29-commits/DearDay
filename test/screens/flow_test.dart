import 'dart:typed_data';

import 'package:dear_day/activity/rules/model.dart';
import 'package:dear_day/activity/rules/schedule.dart';
import 'package:dear_day/activity/store.dart';
import 'package:dear_day/app/state.dart';
import 'package:dear_day/core/backup_rules.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

final tue = Day.ymd(2026, 12, 29);

class FakeBackups implements Backups {
  int savedTimes = 0;
  @override
  bool get canUndo => false;
  @override
  Future<CheckedBackup> check(Uint8List bytes) => throw const BackupProblem('no');
  @override
  Future<Uint8List> export() async => Uint8List(1);
  @override
  Future<void> replaceWith(CheckedBackup backup) async {}
  @override
  Future<void> saved() async => savedTimes++;
  @override
  Future<void> undo() async {}
}

void main() {
  Future<List<Occurrence>> on(App app, Day day) async {
    final data = await app.tester.runAsync(() => ActivityStore(app.db).read(day, day));
    return Schedule(data!, app.container.read(partsProvider)).on(day);
  }

  Finder button(String text) => find.ancestor(of: find.text(text), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton));
  bool enabled(WidgetTester t, String text) => t.widget<ButtonStyleButton>(button(text).last).enabled;

  testWidgets('an empty app explains itself, and a first activity with a reminder can be added', (tester) async {
    final app = await startApp(tester, samples: false);
    expect(find.textContaining('Nothing planned yet'), findsOneWidget);
    await app.tap('add');
    expect(enabled(tester, 'Add activity'), isFalse);
    await app.type('name', 'Badminton');
    expect(find.text('🏸'), findsWidgets);
    await app.tapText('At the start');
    await app.type('note', 'Bring shuttles');
    await app.tap(button('Add activity'));
    final o = (await on(app, tue)).single;
    expect((o.details.name, o.details.emoji, o.details.start, o.details.length), ('Badminton', '🏸', 495, 30));
    expect(find.textContaining('8:15 to 8:45 am'), findsOneWidget);
    expect(app.reminders.waiting.single.at, tuesday(8, 15));
  });

  testWidgets('reminders follow every change', (tester) async {
    final app = await startApp(
      tester,
      samples: false,
      prepare: (db) =>
          ActivityStore(db).addOneOff(tue, const Details(name: 'Call', emoji: '📞', colour: 1, start: 540, length: 30, lead: 5)),
    );
    expect(app.reminders.waiting.single.at, tuesday(8, 55));
    final o = (await on(app, tue)).single;
    await app.tap('tick-${o.key}');
    expect(app.reminders.waiting, isEmpty);
    await app.tap('tick-${o.key}');
    expect(app.reminders.waiting, hasLength(1));
    await app.tapText('Call');
    await app.tap('skip');
    expect(app.reminders.waiting, isEmpty);
    await app.tap('skip');
    await app.tap('remove');
    await app.tapText('Remove it');
    expect(app.reminders.waiting, isEmpty);
    expect(await on(app, tue), isEmpty);
  });

  testWidgets('ticking updates the count, and the real time can be opened', (tester) async {
    final app = await startApp(tester);
    expect(find.text('2 of 13 done today'), findsOneWidget);
    await app.tapText('Breakfast');
    await app.tap('done');
    expect(find.text('3 of 13 done today'), findsOneWidget);
    expect(find.text('Really started'), findsOneWidget);
    await app.tap('done');
    expect(find.text('2 of 13 done today'), findsOneWidget);
  });

  testWidgets('changing a repeated activity asks which days', (tester) async {
    final app = await startApp(tester);
    await app.tapText('Breakfast');
    await app.tap('edit');
    await app.type('name', 'Big breakfast');
    await app.tapText('1 hr');
    await app.tap(button('Save'));
    expect(find.text('Change which days?'), findsOneWidget);
    await app.tapText('Only Tue 29 Dec');
    expect((await on(app, tue)).map((o) => o.details.name), contains('Big breakfast'));
    expect((await on(app, tue.add(1))).map((o) => o.details.name), contains('Breakfast'));
    expect((await on(app, tue.add(1))).map((o) => o.details.name), isNot(contains('Big breakfast')));
  });

  testWidgets('a new routine on days that are taken asks what to do, with nothing chosen for you', (tester) async {
    final app = await startApp(tester);
    await app.tap(find.byTooltip('Routines'));
    await app.tapText('New routine');
    await app.type('routine-name', 'Travel');
    await app.tap('add-item');
    await app.type('name', 'Train');
    await app.tap(button('Add'));
    await app.tapText('Save routine');
    expect(find.text('Some days already have a routine'), findsOneWidget);
    expect(enabled(tester, 'Save'), isFalse);
    final takes = find.text('Travel takes over'), both = find.text('Show both');
    expect(takes, findsNWidgets(4));
    await app.tap(takes.at(0));
    expect(find.textContaining('comes back by itself afterwards'), findsOneWidget);
    for (var i = 1; i < 4; i++) {
      expect(enabled(tester, 'Save'), isFalse);
      await app.tap(both.at(i));
    }
    await app.tap(button('Save').last);
    final names = (await on(app, tue)).map((o) => o.details.name);
    expect(names, containsAll(['Train', 'Deep work']));
    expect(names, isNot(contains('Lunch')));
    // What was already marked stays.
    expect(names, contains('Yoga'));
  });

  testWidgets('a routine can run for a number of days', (tester) async {
    final app = await startApp(tester, samples: false);
    await app.tap(find.byTooltip('Routines'));
    await app.tapText('New routine');
    await app.type('routine-name', 'Course');
    await app.tap('add-item');
    await app.type('name', 'Tablet after food');
    await app.tap(button('Add'));
    await app.type('days', '10');
    expect(find.text('Thursday 7 January'), findsOneWidget);
    await app.type('days', '');
    expect(find.text('No end'), findsWidgets);
    await app.type('days', '3');
    await app.tapText('Save routine');
    expect(await on(app, tue), hasLength(1));
    expect(await on(app, tue.add(2)), hasLength(1));
    expect(await on(app, tue.add(3)), isEmpty);
  });

  testWidgets('stopping a routine keeps the past', (tester) async {
    final app = await startApp(tester);
    Future<Iterable<String>> names(Day day) async => (await on(app, day)).map((o) => o.details.name);
    await app.tap(find.byTooltip('Routines'));
    await app.tapText('Office days');
    final page = find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Stop from today'), 200, scrollable: page);
    await app.tapText('Stop from today');
    await app.tapText('Stop it from today');
    expect(await names(tue.add(1)), isNot(contains('Deep work')));
    expect(await names(tue.add(-1)), contains('Deep work'));
  });

  testWidgets('1 am still shows Tuesday night, and the new day starts with Morning', (tester) async {
    final app = await startApp(tester, now: DateTime(2026, 12, 30, 1, 0));
    expect(find.text('Tuesday'), findsOneWidget);
    expect(find.text('Night'), findsOneWidget);
    app.now = DateTime(2026, 12, 30, 5, 0);
    await tester.pump(const Duration(minutes: 1, seconds: 1));
    await app.settle();
    expect(find.text('Wednesday'), findsOneWidget);
    expect(find.text('30 December, 5:00 am'), findsOneWidget);
  });

  testWidgets('the sky changes at the exact minute the owner chose', (tester) async {
    final app = await startApp(tester, now: tuesday(11, 59));
    expect(find.byKey(const ValueKey('bar-afternoon')), findsOneWidget);
    app.now = tuesday(12, 0);
    await tester.pump(const Duration(minutes: 1, seconds: 1));
    await app.settle();
    expect(find.byKey(const ValueKey('bar-morning')), findsOneWidget);
    expect(find.byKey(const ValueKey('bar-afternoon')), findsNothing);
    const later = DayParts(morning: 300, afternoon: 780, evening: 1020, night: 1260);
    await tester.runAsync(() => SettingsStore(app.db).saveParts(later));
    await app.settle();
    expect(find.byKey(const ValueKey('bar-afternoon')), findsOneWidget);
  });

  testWidgets('the clock stops while the app is out of sight and catches up when it is back', (tester) async {
    final app = await startApp(tester);
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    app.now = tuesday(18, 0);
    await tester.pump(const Duration(minutes: 5));
    expect(app.container.read(clockProvider), tuesday(8, 10));
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await app.settle();
    expect(find.text('Evening'), findsOneWidget);
  });

  testWidgets('week and month open the day that is pressed, and Today comes back', (tester) async {
    final app = await startApp(tester);
    await app.tap('view-month');
    expect(find.text('December'), findsOneWidget);
    await app.tap('month-${tue.add(-3).number}');
    expect(find.text('Saturday'), findsOneWidget);
    await app.tap('today');
    expect(find.text('Tuesday'), findsOneWidget);
    await app.tap('view-week');
    await app.tap(find.byTooltip('Next week'));
    expect(find.text('Next week'), findsOneWidget);
    await app.tap('week-${tue.add(7).number}');
    expect(find.text('5 January 2027'), findsOneWidget);
  });

  testWidgets('a backup reminder appears after a week and can wait until tomorrow', (tester) async {
    Future<App> start(int days) => startApp(
      tester,
      backups: FakeBackups(),
      prepare: (db) => SettingsStore(db).write({SettingsStore.firstOpened: tuesday(8, 0).subtract(Duration(days: days)).toIso8601String()}),
    );
    final app = await start(7);
    expect(find.text('Back up'), findsOneWidget);
    await app.tapText('Later');
    expect(find.text('Back up'), findsNothing);
    app.now = DateTime(2026, 12, 30, 8, 0);
    await tester.pump(const Duration(minutes: 1, seconds: 1));
    await app.settle();
    expect(find.text('Back up'), findsOneWidget);
  });

  testWidgets('no backup reminder before a week has passed', (tester) async {
    await startApp(
      tester,
      backups: FakeBackups(),
      prepare: (db) =>
          SettingsStore(db).write({SettingsStore.firstOpened: tuesday(9, 0).subtract(const Duration(days: 7)).toIso8601String()}),
    );
    expect(find.text('Back up'), findsNothing);
  });
}
