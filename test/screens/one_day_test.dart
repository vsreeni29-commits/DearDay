import 'dart:io';

import 'package:dear_day/app/state.dart';
import 'package:dear_day/core/backup.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/money/store.dart';
import 'package:dear_day/time/store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'food_checks.dart' show inside;
import 'goals_checks.dart' show openGoals;
import 'harness.dart';
import 'money_checks.dart' show accounts, balances, openMoney, salary;
import 'time_checks.dart' show openTime;

/// One day through all six parts, from an empty app to a second device. The check on the emulator does the same.
void main() {
  final tue = Day.ymd(2026, 12, 29), android = TargetPlatformVariant.only(TargetPlatform.android);
  Finder key(String k) => find.byKey(ValueKey(k));

  testWidgets('activity, food, task, reflection, money and goal belong together, and a backup takes them all along', (tester) async {
    final handle = tester.ensureSemantics();
    final folder = Directory.systemTemp.createTempSync('dear day');
    addTearDown(() => folder.deleteSync(recursive: true));
    BackupService? backups;
    final app = await startApp(
      tester,
      size: squareTablet,
      samples: false,
      now: tuesday(7, 30),
      prepare: (db) async {
        backups = BackupService(db, folder);
        await accounts(db);
        await MoneyStore(db).saveRepeat(salary());
      },
    );
    Future<void> at(int hour, int minute) async {
      app.now = tuesday(hour, minute);
      await tester.pump(const Duration(minutes: 1, seconds: 1));
      await app.settle();
    }

    Future<void> open(App app, Module to) async {
      app.container.read(moduleProvider.notifier).open(to);
      await app.settle();
    }

    // The morning: breakfast is planned in Activity, eaten and logged from there.
    await app.tap('add');
    await app.type('name', 'Breakfast');
    await app.tapText('Add activity');
    await at(8, 0);
    await app.tapText('Breakfast');
    await app.tap('log-food');
    await app.type('find-food', 'banana raw');
    await app.tapText('Banana, raw');
    await app.tap('measure-banana');
    await app.tapText('Add');
    await app.tapText('Done');
    expect(find.text('Breakfast is ticked as done.'), findsOneWidget);

    // A task of the Time page goes around it, and stands in Activity by itself.
    await at(8, 5);
    await openTime(app);
    await app.tap('add-task');
    await app.type('name', 'Report');
    for (final guess in ['Optimistic', 'Most likely', 'Pessimistic']) {
      await app.type('length-$guess', switch (guess) {
        'Optimistic' => '20',
        'Most likely' => '30',
        _ => '70',
      });
    }
    await app.tapText('Add task');
    await open(app, Module.activity);
    expect(find.textContaining('Now, until 8:40 am', findRichText: true), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);

    // It is done there, and written about.
    await at(8, 45);
    final task = (await tester.runAsync(() => TimeStore(app.db).read(tue)))!.tasks.single;
    await app.tap('tick-${task.id}');
    await app.tap('open-${task.id}');
    await app.tap('write-about');
    await app.type('words', 'Shorter than I feared.');
    await app.tap('done');
    await open(app, Module.reflect);
    expect(find.text('8:05 to 8:40 am'), findsOneWidget);
    expect(find.textContaining('Shorter than I feared'), findsOneWidget);

    // Lunch is paid by card, and a goal is set.
    await at(13, 0);
    await openMoney(app);
    await app.tap('speak');
    await app.type('sentence', '250 for lunch by credit card');
    await app.tapText('Check it');
    await app.tapText('Save');
    expect((await balances(app)).owed, 1025000);
    await openGoals(app);
    await app.tap('add-goal');
    await app.type('name', 'Bicycle');
    await app.type('goal-target', '20000');
    await app.type('goal-usual', '30000');
    await app.tapText('I choose the amount');
    await app.type('goal-monthly', '5000');
    await app.tapText('Save');
    expect(find.byType(Dialog), findsNothing, reason: 'the form took it');
    expect(find.text('Bicycle'), findsWidgets);

    Future<void> everything(App app) async {
      await open(app, Module.activity);
      await app.tap('view-month');
      expect(find.bySemanticsLabel('Tuesday 29 December, 2 of 2 done'), findsOneWidget);
      await app.tap('view-day');
      await open(app, Module.reflect);
      expect(find.textContaining('Shorter than I feared'), findsOneWidget);
      await open(app, Module.food);
      expect(inside('calories', '122 kcal eaten'), findsOneWidget);
      await open(app, Module.goals);
      expect(find.text('Bicycle', skipOffstage: false), findsWidgets);
      await open(app, Module.money);
      expect((await balances(app)).owed, 1025000);
      final lunch = find.text('Lunch');
      if (lunch.evaluate().isEmpty) await app.tester.scrollUntilVisible(lunch, 200, scrollable: find.byType(Scrollable).first);
      expect(lunch, findsOneWidget);
    }

    await everything(app);
    final file = (await tester.runAsync(() => backups!.export()))!;
    final before = await tester.runAsync(() => _rows(app.db));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));

    // A phone that had nothing but one entry of its own.
    final other = Directory.systemTemp.createTempSync('dear day');
    addTearDown(() => other.deleteSync(recursive: true));
    final second = await startApp(
      tester,
      samples: false,
      now: tuesday(14, 0),
      prepare: (db) async {
        final there = BackupService(db, other);
        await there.replaceWith(await there.check(Uint8List.fromList(file)));
      },
    );
    expect(await tester.runAsync(() => _rows(second.db)), before);
    await everything(second);
    expect(key('tab-Food'), findsOneWidget, reason: 'this was the phone');
    handle.dispose();
  }, variant: android);
}

/// Every row of every table, apart from the settings, where the day of the last backup stands.
Future<Map<String, List<Map<String, Object?>>>> _rows(AppDatabase db) async => {
  for (final t in db.allTables)
    if (t.actualTableName != 'settings')
      t.actualTableName: [for (final r in await db.customSelect('SELECT * FROM ${t.actualTableName} ORDER BY 1').get()) r.data],
};
