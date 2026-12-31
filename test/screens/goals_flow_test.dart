import 'package:dear_day/app/controls.dart' show notStored;
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/goals/rules/goal.dart';
import 'package:dear_day/goals/store.dart';
import 'package:dear_day/goals/ui/outlook.dart' show bandColours;
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:dear_day/money/store.dart';
import 'package:dear_day/theme/sky.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'checks.dart' show contrast;
import 'goals_checks.dart';
import 'harness.dart';
import 'money_checks.dart';

/// A goal for a car, begun on 1 September. By 29 December four questions were asked.
Saving car({int target = 60000000, int monthly = 1250000, Day? from, int? by, bool elsewhere = false, int start = 0, int rate = 0}) =>
    Saving(
      id: 'car',
      name: 'Car',
      emoji: '🚗',
      colour: 2,
      from: from ?? dec29,
      target: target,
      monthly: monthly,
      by: by,
      elsewhere: elsewhere,
      start: start,
      rate: rate,
    );

Saving trip({int target = 6000000, int monthly = 500000, Day? from}) =>
    Saving(id: 'trip', name: 'Trip', emoji: '🏔️', colour: 1, from: from ?? dec29, target: target, monthly: monthly);

Loan laptop({int owed = 36000000, int rate = 0, int extra = 0, Day? from, String? repeat = 'emi', int monthly = 1500000}) => Loan(
  id: 'laptop',
  name: 'Laptop loan',
  emoji: '💻',
  colour: 4,
  from: from ?? dec29,
  start: owed,
  whole: owed,
  monthly: monthly,
  rate: rate,
  extra: extra,
  dueDay: 5,
  repeat: repeat,
);

void main() {
  Future<App> open(
    WidgetTester tester, {
    DateTime? now,
    Size size = squareTablet,
    int? askDay,
    Future<void> Function(GoalStore goals, MoneyStore money)? prepare,
  }) async {
    final app = await startApp(
      tester,
      size: size,
      samples: false,
      now: now ?? tuesday(14, 30),
      prepare: (db) async {
        await accounts(db);
        if (askDay != null) await GoalStore(db).setDay(askDay);
        await prepare?.call(GoalStore(db), MoneyStore(db));
      },
    );
    await openGoals(app);
    return app;
  }

  /// Chooses the 5th of next month in the open calendar.
  Future<void> pickFifth(App app) async {
    await app.tap(find.byTooltip('Next month'));
    await app.tap(find.text('5').hitTestable());
    await app.tapText('OK');
  }

  Future<Goal> goal(App app, String id) async => (await goalBook(app)).goals.firstWhere((g) => g.id == id);
  Future<List<String>> order(App app) async => [for (final g in (await goalBook(app)).goals) g.name];
  Future<int> there(App app, String id) async => (await goalPlan(app)).all.firstWhere((s) => s.goal.id == id).there;

  group('The first time', () {
    testWidgets('the example of the owner: the EMI that ends in 2028 brings the car from 2030 to 2029', (tester) async {
      final app = await open(tester);
      expect(find.byKey(const ValueKey('no-goals')), findsOneWidget);
      await app.tap('add-loan');
      await app.type('name', 'Laptop loan');
      await app.type('loan-owed', '3,60,000');
      await app.type('loan-emi', '15000');
      expect(textOf('outcome'), 'The month of the last EMI will stand here.');
      await app.tap('loan-next');
      await pickFifth(app);
      expect(textOf('outcome'), 'Paid back in December 2028');
      await app.tapText('Save');
      expect(textOf('date-${(await goalBook(app)).goals.single.id}'), 'December 2028');

      await app.tap('add-goal');
      await app.type('name', 'Car');
      await app.type('goal-target', '6 lakh');
      await app.type('goal-monthly', '12500');
      expect(textOf('outcome'), 'November 2029');
      expect(textOf('outcome-more'), '1 year 1 month sooner, thanks to freed money.');
      expect(fieldText('goals-ask-day'), '1');
      await app.type('goals-ask-day', '2');
      await app.tapText('Save');
      final b = await goalBook(app), id = b.goals.last.id;
      expect((b.askDay, b.goals.last.emoji), (2, '🚗'));
      expect((textOf('date-$id'), textOf('note-$id')), ('November 2029', '1 year 1 month sooner, thanks to freed money'));
      expect(find.text('Everything is reached by November 2029'), findsOneWidget);
      expect(find.text('₹15,000 a month goes to Car.'), findsOneWidget);
      expect(find.text('₹27,500 a month is free from then on.'), findsOneWidget);
    });

    testWidgets('a goal needs a name, an amount and a monthly amount', (tester) async {
      final app = await open(tester);
      await app.tap('add-goal');
      await app.tapText('Save');
      expect(find.text('Give it a name'), findsOneWidget);
      expect(find.text('Write how much you need'), findsOneWidget);
      expect(find.textContaining('Write how much you can save each month'), findsOneWidget);
      await app.type('name', 'Camera');
      await app.type('goal-target', '50000');
      await app.type('goal-monthly', '0');
      expect(find.textContaining('No date yet'), findsOneWidget);
      await app.tapText('Save');
      expect((await goalBook(app)).goals.single.monthly, 0);
      expect(find.text('No date yet'), findsOneWidget);
      expect(find.text('It waits for freed money.'), findsOneWidget);
    });

    testWidgets('a loan needs the EMI, its day and what is owed', (tester) async {
      final app = await open(tester);
      await app.tap('add-loan');
      await app.tapText('Save');
      expect(find.text('Write how much is still owed'), findsOneWidget);
      expect(find.text('Write how much the EMI is'), findsOneWidget);
      await app.type('loan-emi', '1000');
      expect(find.text('Choose the day of the next EMI'), findsOneWidget);
      await app.type('rate', '90');
      expect(find.textContaining('Write a rate from 0 to 60'), findsOneWidget);
      expect((await goalBook(app)).goals, isEmpty);
    });
  });

  group('A loan', () {
    testWidgets('with an EMI from Money is filled in and nothing is there twice', (tester) async {
      final app = await open(tester, prepare: (_, money) => money.saveRepeat(emi()));
      await app.tap('add-loan');
      await app.type('loan-owed', '30000');
      await app.tapText('Save');
      expect(find.text('Choose one, so that nothing is entered twice'), findsOneWidget);
      await app.tap('emi-emi');
      expect((fieldText('name'), fieldText('loan-emi')), ('Laptop EMI', '15,000'));
      expect(find.text('5 January 2027'), findsOneWidget);
      expect(textOf('outcome'), 'Paid back in February 2027');
      await app.tapText('Save');
      final b = await book(app);
      expect((await goalBook(app)).goals.single, isA<Loan>().having((l) => l.repeat, 'EMI', 'emi').having((l) => l.dueDay, 'day', 5));
      // The loan ends the EMI by itself.
      expect((b.repeats.single.until, b.repeats.single.last), (Day.ymd(2027, 2, 5), 1500000));
      await app.tap('add-loan');
      expect(find.byKey(const ValueKey('emi-emi')), findsNothing, reason: 'it belongs to a loan already');
    });

    testWidgets('sets up its EMI in Money, which says what it is for', (tester) async {
      final app = await open(tester);
      await app.tap('add-loan');
      await app.type('name', 'Bike loan');
      await app.type('loan-owed', '40000');
      await app.type('rate', '12');
      await app.type('loan-emi', '15000');
      await app.tap('loan-next');
      await pickFifth(app);
      expect(textOf('outcome'), 'Paid back in March 2027');
      expect(textOf('outcome-more'), contains('of interest is still to come'));
      await app.tapText('Save');
      final r = (await book(app)).repeats.single;
      expect((r.title, r.category, r.amount, r.dayOfMonth, r.since), ('Bike loan', loanCategory, 1500000, 5, Day.ymd(2027, 1, 5)));
      expect(r.until, Day.ymd(2027, 3, 5));
      expect(r.last, lessThan(1500000));
      await openMoney(app);
      await app.tapText('Bike loan');
      expect(textOf('until-goal'), startsWith('It pays Bike loan in Goals and ends with it: the last one is '));
    });

    testWidgets('that its EMI cannot pay back says so', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, _) => goals.save(laptop(owed: 10000000, rate: 24000), emi: emi(amount: 150000)),
      );
      expect(textOf('date-laptop'), 'Never');
      expect(textOf('note-laptop'), 'The interest is ₹2,000 a month. ₹1,500 does not cover it.');
      expect(find.text('No dates yet'), findsOneWidget);
      await app.tap('open-laptop');
      await app.tap('goal-change');
      expect(textOf('outcome'), startsWith('This never ends. The interest is ₹2,000 a month'));
      await app.type('loan-emi', '5000');
      expect(textOf('outcome'), startsWith('Paid back in '));
      await app.tapText('Save');
      expect((await book(app)).repeats.single.amount, 500000);
      expect((await goal(app, 'laptop')).monthly, 500000);
      expect(textOf('goal-date'), isNot('Never'));
    });

    testWidgets('ends sooner with what is paid extra, and Money knows of it', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(laptop(), emi: emi()));
      expect(textOf('date-laptop'), 'December 2028');
      await app.tap('open-laptop');
      await app.tap('goal-extra');
      await app.type('goal-amount', '4 lakh');
      expect(find.text('Only ₹3,60,000 is owed.'), findsOneWidget);
      await app.type('goal-amount', '30000');
      await app.tapText('Save');
      expect(find.text('Saved. Laptop loan moves to October 2028, 2 months sooner.'), findsWidgets);
      expect(textOf('goal-date'), 'October 2028');
      expect(find.textContaining(', Extra'), findsOneWidget);
      final e = (await book(app)).entries.single;
      expect((e.kind, e.amount, e.goal, e.category), (Kind.spent, 3000000, 'laptop', loanCategory));
      await app.tapText('Undo');
      expect((await book(app)).entries, isEmpty);
      expect(textOf('goal-date'), 'December 2028');
    });

    testWidgets('whose EMI is gone from Money offers to put it back', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await goals.save(laptop(), emi: emi());
          await money.removeRepeat('emi');
        },
      );
      await app.tap('open-laptop');
      expect(find.textContaining('Its EMI is not in Money any more'), findsOneWidget);
      await app.tapText('Put it back');
      expect(find.textContaining('Its EMI is not in Money any more'), findsNothing);
      expect((await book(app)).repeats.single.amount, 1500000);
    });

    testWidgets('that was written wrongly is put right without losing what was paid', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(laptop(), emi: emi()));
      await app.tap('open-laptop');
      await app.tap('goal-change');
      expect((fieldText('loan-owed'), fieldText('loan-emi')), ('3,60,000', '15,000'));
      await app.tapText('Save');
      expect((await goal(app, 'laptop')).start, 36000000, reason: 'nothing was changed');
      await app.tap('goal-change');
      await app.type('loan-owed', '45000');
      expect(textOf('outcome'), 'Paid back in March 2027');
      await app.tapText('Save');
      expect(textOf('goal-date'), 'March 2027');
      expect((await book(app)).repeats.single.until, Day.ymd(2027, 3, 5));
    });
  });

  group('The questions', () {
    final september = Day.ymd(2026, 9, 1);

    testWidgets('yes, another amount and not this month move the date', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(car(from: Day.ymd(2026, 12, 1))));
      expect(find.byKey(const ValueKey('ask-car-24323')), findsOneWidget);
      expect(find.textContaining('Did you save ₹12,500 for Car?'), findsOneWidget);
      expect(textOf('date-car'), 'November 2030');
      await app.tapText('Yes');
      expect(find.text('Saved. Car stays on November 2030.'), findsOneWidget);
      expect(find.textContaining('Did you save'), findsNothing);
      expect(await there(app, 'car'), 1250000);

      await app.tapText('Undo');
      expect(find.textContaining('Did you save'), findsOneWidget);
      expect(await there(app, 'car'), 0);

      await app.tapText('No');
      expect(find.text('Saved. Car moves to December 2030, 1 month later.'), findsOneWidget);
      expect(textOf('date-car'), 'December 2030');
      await app.tapText('Undo');

      await app.tapText('Another amount');
      expect(fieldText('goal-amount'), '12,500');
      await app.type('goal-amount', '50000');
      await app.tapText('Save');
      expect(find.text('Saved. Car moves to August 2030, 3 months sooner.'), findsOneWidget);
      expect(await there(app, 'car'), 5000000);
      expect((await book(app)).entries, isEmpty, reason: 'it stays in the bank account');
    });

    testWidgets('older months come first, and all of them can be answered at once', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(car(from: september)));
      expect(find.text('4 questions, from September 2026 on.'), findsOneWidget);
      expect(find.textContaining('Did you save ₹12,500 for Car in September?'), findsOneWidget);
      expect(find.textContaining('in October?'), findsNothing);
      await app.tapText('Yes');
      expect(find.textContaining('Did you save ₹12,500 for Car in October?'), findsOneWidget);
      await app.tapText('Yes to all of them');
      expect(find.textContaining('Did you save'), findsNothing);
      expect(await there(app, 'car'), 5000000);
      await app.tapText('Undo');
      expect(await there(app, 'car'), 1250000);
      expect(find.text('3 questions, from October 2026 on.'), findsOneWidget);
    });

    testWidgets('a tab says that something is asked, until it is answered', (tester) async {
      for (final size in [squareTablet, phone]) {
        final app = await open(
          tester,
          size: size,
          askDay: 2,
          prepare: (goals, _) => goals.save(car(from: Day.ymd(2026, 12, 1))),
        );
        expect(find.byKey(const ValueKey('goals-ask-sign')), findsNothing, reason: 'the question can be seen');
        await openMoney(app);
        expect(find.byKey(const ValueKey('goals-ask-sign')), findsOneWidget);
        await openGoals(app);
        await app.tapText('Yes');
        await openMoney(app);
        expect(find.byKey(const ValueKey('goals-ask-sign')), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('freed money is asked about too, and reaching a goal is a reason to be glad', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, _) async {
          await goals.save(trip(target: 1000000, from: Day.ymd(2026, 10, 1)));
          await goals.save(car(from: Day.ymd(2026, 10, 1)));
        },
      );
      await app.tap(find.descendant(of: find.byKey(const ValueKey('ask-trip-24321')), matching: find.text('Yes')));
      await app.tap(find.descendant(of: find.byKey(const ValueKey('ask-car-24321')), matching: find.text('Yes')));
      await app.tap(find.descendant(of: find.byKey(const ValueKey('ask-trip-24322')), matching: find.text('Yes')));
      expect(find.text('🎉 Trip is reached. ₹5,000 a month goes on to Car.'), findsOneWidget);
      expect(find.text('Reached in November 2026'), findsOneWidget);
      await app.tapText('Yes');
      expect(find.textContaining('Did you save ₹17,500 for Car? ₹5,000 of it is freed money.'), findsOneWidget);
      await app.tapText('Yes');
      expect(await there(app, 'car'), 2 * 1250000 + 1750000);
    });

    testWidgets('the day and the reminder can be changed', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(car()));
      expect(app.reminders.waiting, hasLength(1), reason: 'only the card bill');
      await app.tapText('Asks on the 2nd of each month');
      await app.type('goals-ask-day', '7');
      await app.tap('goals-remind');
      await app.tapText('Save');
      expect(find.text('Asks on the 7th of each month, with a reminder'), findsOneWidget);
      final mine = app.reminders.waiting.where((r) => r.title.contains('goals')).single;
      expect((mine.at, mine.body), (DateTime(2027, 1, 7, 9), 'Did you save for Car this month? Say so in Dear Day.'));
    });

    testWidgets('an answer that could not be stored is said', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(car(from: Day.ymd(2026, 12, 1))));
      await failToSave(app, 'goal_months');
      await app.tapText('Yes');
      expect(find.text(notStored), findsOneWidget);
      expect(find.textContaining('Did you save'), findsOneWidget);
    });
  });

  group('The order', () {
    testWidgets('dragging a goal changes every date', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, _) async {
          await goals.save(laptop(owed: 6000000), emi: emi());
          await goals.save(car());
          await goals.save(trip(target: 20000000));
        },
      );
      final before = (textOf('date-car'), textOf('date-trip'));
      expect(await order(app), ['Laptop loan', 'Car', 'Trip']);
      final hand = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('drag-trip'))));
      await tester.pump(const Duration(milliseconds: 100));
      final up = tester.getCenter(find.byKey(const ValueKey('drag-car'))) - tester.getCenter(find.byKey(const ValueKey('drag-trip')));
      for (var i = 1; i <= 12; i++) {
        await hand.moveBy(up / 10);
        await tester.pump(const Duration(milliseconds: 20));
      }
      await hand.up();
      await app.settle();
      expect(await order(app), ['Laptop loan', 'Trip', 'Car']);
      expect(textOf('date-trip'), isNot(before.$2));
      expect(textOf('date-car'), isNot(before.$1));
      expect(find.text('₹15,000 a month goes to Trip.'), findsOneWidget);
    });

    testWidgets('a long press on a row lifts it, a quick one opens it', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, _) async {
          await goals.save(car());
          await goals.save(trip());
        },
      );
      final hand = await tester.startGesture(tester.getCenter(find.text('Trip')));
      await tester.pump(const Duration(milliseconds: 450));
      for (var i = 1; i <= 12; i++) {
        await hand.moveBy(const Offset(0, -14));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await hand.up();
      await app.settle();
      expect(await order(app), ['Trip', 'Car']);
      await app.tapText('Trip');
      expect(find.byKey(const ValueKey('goal-date')), findsOneWidget);
    });
  });

  group('One goal', () {
    testWidgets('trying out a little more each month, and taking it', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(car()));
      await app.tap('open-car');
      expect(textOf('goal-date'), 'December 2030');
      await app.tap('more-5000');
      expect((textOf('outcome'), textOf('outcome-more')), ('November 2029', '1 year 1 month sooner.'));
      await app.type('more-other', '7500');
      expect(textOf('outcome'), 'June 2029');
      expect((await goal(app, 'car')).monthly, 1250000, reason: 'it was only tried out');
      await app.tap('more-take');
      expect((await goal(app, 'car')).monthly, 2000000);
      expect(textOf('goal-date'), 'June 2029');
      expect(find.byKey(const ValueKey('outcome')), findsNothing);
    });

    testWidgets('a little more on a loan saves interest, and is asked about from then on', (tester) async {
      final app = await open(tester, prepare: (goals, _) => goals.save(laptop(rate: 12000), emi: emi()));
      await app.tap('open-laptop');
      await app.tap('more-5000');
      expect(textOf('outcome-more'), allOf(contains('sooner.'), contains('less interest.')));
      await app.tap('more-take');
      expect((await goal(app, 'laptop') as Loan).extra, 500000);
      expect((await goalBook(app)).askDay, 1);
      expect(find.text('Extra each month'), findsOneWidget);
    });

    testWidgets('adding money and taking some out', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(car()));
      await app.tap('open-car');
      expect(find.byKey(const ValueKey('goal-out')), findsNothing);
      await app.tap('goal-add');
      await app.tapText('Save');
      expect(find.text('Write how much it was.'), findsOneWidget);
      await app.type('goal-amount', '1 lakh');
      await app.tapText('Save');
      expect(textOf('goal-far'), '₹1,00,000 of ₹6,00,000');
      expect(find.text('Saved. Car moves to April 2030, 8 months sooner.'), findsWidgets);
      await app.tap('goal-out');
      await app.type('goal-amount', '200000');
      expect(find.text('Only ₹1,00,000 is there.'), findsOneWidget);
      await app.type('goal-amount', '40000');
      await app.tapText('Save');
      expect(textOf('goal-far'), '₹60,000 of ₹6,00,000');
      // Each of the two can be changed or taken away.
      await app.tap(find.textContaining(', Set aside'));
      await app.type('goal-amount', '90000');
      await app.tapText('Save');
      expect(textOf('goal-far'), '₹50,000 of ₹6,00,000');
      await app.tap(find.textContaining(', Taken out'));
      await app.tap('goal-amount-remove');
      expect(textOf('goal-far'), '₹90,000 of ₹6,00,000');
    });

    testWidgets('a wished date works out the amount, and says when it slips', (tester) async {
      final app = await open(tester, askDay: 2, now: DateTime(2026, 12, 29, 14));
      await app.tap('add-goal');
      await app.type('name', 'Car');
      await app.type('goal-target', '600000');
      await app.tapText('The date');
      await app.tap('goal-by');
      await app.tap('year-after');
      await app.tap('pick-month-${monthOf(Day.ymd(2028, 12, 1))}');
      expect(textOf('outcome'), '₹25,000 a month');
      await app.tapText('Save');
      final id = (await goalBook(app)).goals.single.id, g = await goal(app, id) as Saving;
      expect((g.monthly, g.by), (2500000, monthOf(Day.ymd(2028, 12, 1))));
      expect(textOf('date-$id'), 'December 2028');

      // Two months later nothing was saved.
      app.now = DateTime(2027, 2, 20, 14);
      await tester.pump(const Duration(minutes: 1));
      await app.settle();
      await app.tapText('No');
      await app.tapText('No');
      expect(textOf('note-$id'), 'After your wish, December 2028');
      await app.tap('open-$id');
      expect(find.textContaining('2 months later than you wished. ₹27,273 a month still reaches December 2028.'), findsOneWidget);
      await app.tapText('Save that much');
      expect(textOf('goal-date'), 'December 2028');
      expect((await goal(app, id)).monthly, 2727300);
    });

    testWidgets('a wish that is too close cannot be saved', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(car()));
      await app.tap('open-car');
      await app.tap('goal-change');
      await app.tapText('The date');
      await app.tapText('Save');
      expect(find.text('Choose the month you wish for'), findsOneWidget);
      await app.tap('goal-by');
      await app.tap('year-before');
      await app.tap('pick-month-${monthOf(Day.ymd(2027, 1, 1))}');
      expect(textOf('outcome'), '₹6,00,000 a month', reason: 'all of it at once is possible');
      // What was worked out is where the other way begins.
      await app.tapText('The amount each month');
      expect(fieldText('goal-monthly'), '6,00,000');
    });

    testWidgets('that is reached can be put away, and brought back', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, _) async {
          await goals.save(trip(target: 1000000));
          await goals.put(trip(), 1000000, dec29);
        },
      );
      expect(find.text('Everything is reached'), findsOneWidget);
      await app.tap('open-trip');
      await app.tapText('I used it');
      expect(find.text('Trip is put away. Well done!'), findsOneWidget);
      expect((await goal(app, 'trip')).closed, dec29);
      await app.tapText('Undo');
      expect((await goal(app, 'trip')).closed, isNull);
    });

    testWidgets('is only deleted after a question', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(laptop(), emi: emi()));
      await app.tap('open-laptop');
      await app.tap('goal-delete');
      expect(find.textContaining('What was paid stays in Money, and so does its EMI.'), findsOneWidget);
      await app.tapText('Cancel');
      expect((await goalBook(app)).goals, hasLength(1));
      await app.tap('goal-delete');
      await app.tapText('Delete it');
      expect((await goalBook(app)).goals, isEmpty);
      expect((await book(app)).repeats, hasLength(1));
      expect(find.byKey(const ValueKey('no-goals')), findsOneWidget);
    });

    testWidgets('pressing Save twice stores it once, and a failure keeps the form open', (tester) async {
      final app = await open(tester, askDay: 2);
      await app.tap('add-goal');
      await app.type('name', 'Camera');
      await app.type('goal-target', '50000');
      await app.type('goal-monthly', '5000');
      final works = await failToSave(app, 'goals');
      await app.tapText('Save');
      expect(find.text(notStored), findsOneWidget);
      expect(find.text('New saving goal'), findsOneWidget);
      await works();
      await tester.tap(find.text('Save'));
      await tester.tap(find.text('Save'), warnIfMissed: false);
      await app.settle();
      expect((await goalBook(app)).goals, hasLength(1));
      expect(find.text('Your goals'), findsOneWidget);
    });
  });

  group('Where the money is', () {
    testWidgets('in the bank account: the balance stays and Money says what is set aside', (tester) async {
      final app = await open(tester, askDay: 2);
      await app.tap('add-goal');
      await app.type('name', 'Car');
      await app.type('goal-target', '600000');
      await app.type('goal-there', '20000');
      await app.type('goal-monthly', '12500');
      await app.tapText('Save');
      await openMoney(app);
      expect(textOf('available'), '₹50,000');
      expect(textOf('set-aside'), '₹20,000 of it is set aside for goals. Without that it is ₹30,000.');
      expect((await book(app)).entries, isEmpty);
    });

    testWidgets('somewhere else: the balance goes down, and it is no spending', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(car(elsewhere: true, from: Day.ymd(2026, 12, 1))));
      await app.tapText('Yes');
      final e = (await book(app)).entries.single;
      expect((e.kind, e.amount, e.title, e.goal, e.day), (Kind.saved, 1250000, 'Saved for Car', 'car', Day.ymd(2026, 12, 2)));
      await openMoney(app);
      expect(textOf('available'), '₹37,500');
      expect(find.byKey(const ValueKey('set-aside')), findsNothing);
      expect(Use.of((await book(app)).entries).moneyOut, 0, reason: 'nothing was spent');
      await app.tapText('Saved for Car');
      expect(find.text('It belongs to Goals. What you change here counts there too.'), findsOneWidget);
      await app.type('amount', '10000');
      await app.tapText('Save');
      expect(await there(app, 'car'), 1000000);
    });

    testWidgets('moving it elsewhere asks what became of the money that is there', (tester) async {
      Future<App> start() => open(
        tester,
        askDay: 2,
        prepare: (goals, _) async {
          await goals.save(car());
          await goals.put(car(), 2000000, dec29);
        },
      );
      var app = await start();
      Future<void> move(String answer) async {
        await app.tap('open-car');
        await app.tap('goal-change');
        await app.tapText('Somewhere else');
        await app.type('rate', '6.5');
        await app.tapText('Save');
        expect(find.text('And the ₹20,000 that are there?'), findsOneWidget);
        await app.tapText(answer);
      }

      await move('I moved them out');
      expect((await balances(app)).available, 3000000);
      expect(await there(app, 'car'), 2000000);
      final g = await goal(app, 'car') as Saving;
      expect((g.elsewhere, g.rate), (true, 6500));
      await tester.pumpWidget(const SizedBox());

      app = await start();
      await move('They stay where they are');
      expect((await balances(app)).available, 5000000);
      expect(await there(app, 'car'), 2000000);
    });

    testWidgets('more set aside than there is gets said', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, _) async {
          await goals.save(car());
          await goals.put(car(), 7000000, dec29);
        },
      );
      await openMoney(app);
      expect(textOf('set-aside'), 'Your goals should have ₹70,000 of it. That is ₹20,000 more than there is.');
    });
  });

  group('Every month', () {
    testWidgets('shows what is left of the salary after EMIs and goals', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await money.saveRepeat(salary());
          await money.saveRepeat(
            Repeat(
              id: 'rent',
              title: 'Rent',
              category: 'rent',
              kind: Kind.spent,
              amount: 2200000,
              dayOfMonth: 3,
              month: monthOf(dec29),
              since: dec29,
            ),
          );
          await goals.save(laptop(), emi: emi());
          await goals.save(car());
        },
      );
      expect(
        (textOf('each-in'), textOf('each-emis'), textOf('each-goals'), textOf('each-left')),
        ('₹85,000', '−₹15,000', '−₹12,500', '₹57,500'),
      );
      expect(textOf('each-others'), '₹22,000 of it goes to rent and other things that repeat. ₹35,500 is for everything else.');
      await app.tap('open-car');
      await app.tap('more-other');
    });

    testWidgets('compares what is left with what was really spent', (tester) async {
      Future<App> spending(int each) => open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await money.saveRepeat(salary());
          await money.saveAccounts(Accounts(from: Day.ymd(2026, 10, 1), bank: 5000000));
          await goals.save(car());
          for (final month in [10, 11]) {
            await money.save(Entry(id: 'e$month', day: Day.ymd(2026, month, 1), kind: Kind.spent, amount: each * month, title: 'Shopping'));
          }
        },
      );
      await spending(400000);
      expect(textOf('each-real'), 'Besides EMIs you really spent ₹42,000 a month in the last 2 months. That leaves ₹30,500.');
      await spending(800000);
      expect(
        textOf('each-real'),
        'Besides EMIs you really spent ₹84,000 a month in the last 2 months. That is ₹11,500 more than what is left.',
      );
    });

    testWidgets('asks for the salary when Money does not know it', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(car()));
      await app.tap('goals-salary');
      await app.type('amount', '85000');
      await app.tap('category-$salaryCategory');
      await app.tapText('Save');
      expect(textOf('each-in'), '₹85,000');
    });
  });

  group('The picture', () {
    testWidgets('a month that is pressed shows its amounts', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, _) async {
          await goals.save(laptop(), emi: emi());
          await goals.save(car());
        },
      );
      expect((textOf('picture-month'), textOf('given-car')), ('January 2027: ₹27,500', '🚗 Car ₹12,500'));
      final box = tester.getRect(find.byKey(const ValueKey('picture')));
      // January 2027 to November 2029 are 35 months. The 25th is January 2029.
      await tester.tapAt(Offset(box.left + box.width * 24.5 / 35, box.center.dy));
      await app.settle();
      expect(
        (textOf('picture-month'), textOf('given-car'), textOf('given-laptop')),
        ('January 2029: ₹27,500', '🚗 Car ₹27,500', '💻 Laptop loan ₹0'),
      );
      await tester.dragFrom(Offset(box.left + box.width * 24.5 / 35, box.center.dy), Offset(-box.width * 2 / 35, 0));
      await app.settle();
      expect(textOf('picture-month'), 'November 2028: ₹27,500');
      expect(find.bySemanticsLabel('Month'), findsOneWidget);
      handle.dispose();
    });

    test('its colours stand out from every ground they lie on', () {
      for (final part in DayPart.values) {
        for (final c in bandColours) {
          expect(contrast(c, Sky.of(part).deep), greaterThan(3), reason: '$c in the $part');
        }
      }
      expect(bandColours, hasLength(cardColours.length));
    });

    testWidgets('a stop of the road opens its goal', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(car()));
      await app.tap('road-car');
      expect(textOf('goal-date'), 'December 2030');
    });
  });
}
