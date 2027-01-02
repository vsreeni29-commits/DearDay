import 'package:dear_day/app/controls.dart' show Panel, notStored;
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/goals/rules/goal.dart';
import 'package:dear_day/goals/store.dart';
import 'package:dear_day/goals/ui/outlook.dart' show bandColours;
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/money.dart' show rupees;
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

Saving trip({int target = 6000000, int monthly = 500000, Day? from, int? by}) =>
    Saving(id: 'trip', name: 'Trip', emoji: '🏔️', colour: 1, from: from ?? dec29, target: target, monthly: monthly, by: by);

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

int m(int year, int month) => monthOf(Day.ymd(year, month, 1));

Repeat goesOut(String id, String title, String category, int rupees, int day, {Day? until}) => Repeat(
  id: id,
  title: title,
  category: category,
  kind: Kind.spent,
  amount: rupees * 100,
  dayOfMonth: day,
  month: m(2027, 1),
  since: Day.ymd(2027, 1, 1),
  until: until,
);
final rent = goesOut('rent', 'Rent', 'rent', 22000, 3), rd = goesOut('rd', 'Monthly RD', 'bills', 2000, 10);

/// A salary of 85,000, a rent, a loan until December 2028 and 18,000 for everyday life. 30,000 a month is left for goals.
Future<void> life(GoalStore goals, MoneyStore money) async {
  await money.saveRepeat(salary());
  await money.saveRepeat(rent);
  await goals.setEveryday(1800000);
  await goals.save(laptop(), emi: emi());
}

/// The rupees that a text begins with.
int rupeesOf(String key) => int.parse(RegExp(r'₹([\d,]+)').firstMatch(textOf(key))![1]!.replaceAll(',', ''));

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
      expect(textOf('alone'), 'The month of the last EMI will stand here.');
      await app.tap('loan-next');
      await pickFifth(app);
      expect(textOf('alone'), 'With the EMIs alone: December 2028');
      await app.tapText('Save');
      expect(textOf('date-${(await goalBook(app)).goals.single.id}'), 'December 2028');

      await app.tap('add-goal');
      await app.type('name', 'Car');
      await app.type('goal-target', '6 lakh');
      await app.tapText('I choose the amount');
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

    testWidgets('a goal needs a name, an amount and a month or a monthly amount', (tester) async {
      final app = await open(tester);
      await app.tap('add-goal');
      await app.tapText('Save');
      expect(find.text('Give it a name'), findsOneWidget);
      expect(find.text('Write how much you need'), findsOneWidget);
      expect(find.text('Choose the month you want it in'), findsOneWidget);
      await app.tapText('I choose the amount');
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
      expect(find.text('Choose one, so that nothing is counted twice'), findsOneWidget);
      await app.tap('emi-emi');
      expect((fieldText('name'), fieldText('loan-emi')), ('Laptop EMI', '15,000'));
      expect(find.text('5 January 2027'), findsOneWidget);
      expect(textOf('alone'), 'With the EMIs alone: February 2027');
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
      expect(textOf('alone'), 'With the EMIs alone: March 2027');
      expect(textOf('alone-more'), matches(r'^₹[\d,]+ of interest is still to come\.$'), reason: 'an estimate has no paise');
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
      expect(textOf('alone'), startsWith('This never ends. The interest is ₹2,000 a month'));
      await app.type('loan-emi', '5000');
      expect(textOf('alone'), startsWith('With the EMIs alone: '));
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
      expect(textOf('alone'), 'With the EMIs alone: March 2027');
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
        // On a phone the message lies over the tabs until it goes away.
        await tester.pump(const Duration(seconds: 9));
        await app.settle();
        await openMoney(app);
        expect(find.text('Your goals'), findsNothing, reason: 'Money is open');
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

    testWidgets('a goal that would come too late after dragging gets the amount it needs, and Undo brings all of it back', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, _) async {
          await goals.save(laptop(owed: 6000000), emi: emi());
          await goals.save(car(target: 30000000, monthly: 1500000, by: m(2027, 12)));
          await goals.save(trip(target: 24000000, monthly: 1000000, by: m(2028, 12)));
        },
      );
      expect((textOf('date-car'), textOf('date-trip')), ('December 2027', 'March 2028'));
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
      expect(find.text('Car needs ₹25,000 a month now, to be there in December 2027.'), findsOneWidget);
      expect((textOf('date-car'), (await goal(app, 'car')).monthly), ('December 2027', 2500000));
      expect((await goal(app, 'trip')).monthly, 1000000, reason: 'it comes sooner than it has to');
      await app.tapText('Undo');
      expect(await order(app), ['Laptop loan', 'Car', 'Trip']);
      expect((await goal(app, 'car')).monthly, 1500000);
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
      expect(find.text('On top each month'), findsOneWidget);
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
      // Nothing stands at the bottom of an open window, so the message lies there and not higher, on the entries.
      final window = find.byType(Panel);
      final message = find.descendant(
        of: find.descendant(of: window, matching: find.byType(SnackBar)),
        matching: find.byType(Material),
      );
      expect(tester.getRect(window).bottom - tester.getRect(message.first).bottom, inInclusiveRange(0, 20));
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
      expect(textOf('note-$id'), '2 months after your wish, December 2028');
      await app.tap('open-$id');
      expect(find.textContaining('2 months later than you wished. With ₹27,273 a month it is still December 2028.'), findsOneWidget);
      await app.tapText('Take that');
      expect(textOf('goal-date'), 'December 2028');
      expect((await goal(app, id)).monthly, 2727300);
    });

    testWidgets('a wish that is too close cannot be saved', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (goals, _) => goals.save(car()));
      await app.tap('open-car');
      await app.tap('goal-change');
      await app.tapText('I choose the month');
      await app.tapText('Save');
      expect(find.text('Choose the month you want it in'), findsOneWidget);
      await app.tap('goal-by');
      await app.tap('year-before');
      await app.tap('pick-month-${monthOf(Day.ymd(2027, 1, 1))}');
      expect(textOf('outcome'), '₹6,00,000 a month', reason: 'all of it at once is possible');
      // What was worked out is where the other way begins.
      await app.tapText('I choose the amount');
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
      await app.tapText('I choose the amount');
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

  group('How much to save', () {
    testWidgets('the month is asked, and the app says the amount and what stays free', (tester) async {
      final app = await open(tester, askDay: 2, prepare: life);
      await app.tap('add-goal');
      await app.type('name', 'Car');
      await app.type('goal-target', '6 lakh');
      expect(textOf('outcome'), 'The amount for each month will stand here.');
      await app.tap('goal-by');
      await app.tap('year-after');
      await app.tap('pick-month-${m(2028, 12)}');
      expect(
        (textOf('outcome'), textOf('outcome-more')),
        ('₹25,000 a month', 'Then you have it in December 2028. ₹5,000 a month is still free after that.'),
      );
      await app.tapText('Save');
      final g = (await goalBook(app)).goals.last as Saving;
      expect((g.monthly, g.by), (2500000, m(2028, 12)));
      expect(textOf('need-${g.id}'), 'Save ₹25,000 a month');
      expect(find.textContaining('Save ₹25,000 a month for all of them.'), findsOneWidget);
    });

    testWidgets('a month that cannot be reached with what is left names the earliest one', (tester) async {
      final app = await open(tester, askDay: 2, prepare: life);
      await app.tap('add-goal');
      await app.type('name', 'Car');
      await app.type('goal-target', '6 lakh');
      await app.tap('goal-by');
      await app.tap('pick-month-${m(2027, 12)}');
      expect(
        (textOf('outcome'), textOf('outcome-more')),
        ('December 2027 is not possible with what is left.', 'With all of that, August 2028 is the earliest.'),
      );
      await app.tapText('Save');
      expect((await goalBook(app)).goals, hasLength(1), reason: 'only the loan');
      await app.tap('take-earliest');
      expect(textOf('outcome'), '₹30,000 a month');
      expect(find.text('August 2028'), findsOneWidget);
      expect(textOf('outcome-more'), 'Then you have it in August 2028. That is all that is left each month.');
      await app.tapText('Save');
      expect((await goalBook(app)).goals, hasLength(2));
    });

    testWidgets('without a salary in Money the app says that it cannot check', (tester) async {
      final app = await open(tester, askDay: 2);
      await app.tap('add-goal');
      expect(find.byKey(const ValueKey('no-salary')), findsOneWidget);
    });

    testWidgets('says when less than that is left at first', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await money.saveRepeat(salary());
          await money.saveRepeat(goesOut('rent', 'Rent', 'rent', 22000, 3, until: Day.ymd(2027, 3, 31)));
          await goals.setEveryday(5500000);
        },
      );
      await app.tap('add-goal');
      await app.type('name', 'Car');
      await app.type('goal-target', '324000');
      await app.tap('goal-by');
      await app.tap('pick-month-${m(2027, 12)}');
      // 8,000 are left until March, and 30,000 from April on: 24,000 and nine times 30,000 are 2,94,000. One year is too short.
      expect(textOf('outcome-more'), contains('January 2028 is the earliest.'));
      await app.tap('take-earliest');
      expect(textOf('outcome'), '₹30,000 a month');
      expect(textOf('outcome-more'), 'Then you have it in January 2028. In January only ₹8,000 is left for it. That is counted in.');
      await app.tapText('Save');
      final g = (await goalBook(app)).goals.single;
      expect(textOf('note-${g.id}'), 'Only ₹8,000 is left for it in January');
    });

    testWidgets('asks what life costs as long as Money cannot know it, and counts it at once', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await money.saveRepeat(salary());
          await money.saveRepeat(rent);
        },
      );
      await app.tap('add-goal');
      await app.type('name', 'Car');
      await app.type('goal-target', '6 lakh');
      await app.tap('goal-by');
      await app.tap('pick-month-${m(2027, 12)}');
      expect(textOf('outcome'), '₹50,000 a month', reason: 'the rent leaves 63,000');
      await app.type('goal-usual', '18000');
      expect(textOf('outcome'), 'December 2027 is not possible with what is left.');
      expect(textOf('outcome-more'), 'With all of that, February 2028 is the earliest.');
      await app.tap('take-earliest');
      expect(textOf('outcome'), '₹42,858 a month');
      await app.tapText('Save');
      expect((await goalBook(app)).rough, 1800000);
      expect((textOf('each-everyday'), textOf('each-left')), ('−₹18,000', '₹45,000'));
      await app.tap('add-goal');
      expect(find.byKey(const ValueKey('goal-usual')), findsNothing, reason: 'it was answered');
    });

    testWidgets('a loan that shall be closed sooner asks that too', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await money.saveRepeat(salary());
          await money.saveRepeat(emi());
        },
      );
      await app.tap('add-loan');
      await app.tap('emi-emi');
      await app.type('loan-owed', '3,60,000');
      expect(find.byKey(const ValueKey('goal-usual')), findsNothing, reason: 'the EMIs are paid all the same');
      await app.tapText('By a month I choose');
      await app.tap('goal-by');
      await app.tap('year-before');
      await app.tap('pick-month-${m(2027, 6)}');
      expect(textOf('outcome'), '₹45,000 a month on top of the EMI');
      await app.type('goal-usual', '40000');
      expect(textOf('outcome'), 'June 2027 is not possible with what is left.');
      await app.tap('take-earliest');
      await app.tapText('Save');
      final b = await goalBook(app);
      // 15,000 and 30,000 a month pay 3,60,000 in eight months.
      expect((b.rough, (b.goals.single as Loan).by), (4000000, m(2027, 8)));
    });

    testWidgets('a recurring payment of Money can belong to a saving goal', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await life(goals, money);
          await money.saveRepeat(rd);
        },
      );
      await app.tap('add-goal');
      await app.type('name', 'Car');
      await app.type('goal-target', '6 lakh');
      await app.tap('goal-by');
      await app.tap('year-after');
      await app.tap('pick-month-${m(2028, 12)}');
      expect(find.byKey(const ValueKey('payment-emi')), findsNothing, reason: 'it belongs to the loan');
      expect(find.byKey(const ValueKey('payment-rent')), findsOneWidget);
      await app.tap('payment-rd');
      expect(textOf('outcome'), '₹23,000 a month');
      expect(textOf('outcome-more'), startsWith('Besides the ₹2,000 that goes to it by itself.'));
      await app.tapText('Save');
      final g = (await goalBook(app)).goals.last as Saving;
      expect((g.repeat, g.monthly), ('rd', 2300000));
      expect(textOf('need-${g.id}'), 'Save ₹23,000 a month, and ₹2,000 goes by itself');
      await app.tap('open-${g.id}');
      expect(find.text('₹2,000 on the 10th'), findsOneWidget);
      await app.tap('goal-change');
      expect(textOf('outcome'), '₹23,000 a month');
      for (var i = 0; i < 2; i++) {
        await tester.binding.handlePopRoute();
        await app.settle();
      }
      await openMoney(app);
      await app.tapText('Monthly RD');
      expect(textOf('goes-to'), 'It goes to Car in Goals.');
      expect(find.byKey(const ValueKey('money-until')), findsOneWidget, reason: 'the owner decides when it ends');
    });

    testWidgets('a payment that goes on for a goal that is reached can be ended', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await money.saveRepeat(rd);
          await goals.save(trip(target: 1000000, monthly: 100000).copyWith(repeat: () => 'rd'));
          await goals.put(trip(), 1000000, dec29);
          await goals.save(car());
        },
      );
      await app.tap('open-trip');
      expect(find.textContaining('₹2,000 a month still goes to it from Money'), findsOneWidget);
      await app.tapText('End it');
      expect(find.textContaining('still goes to it from Money'), findsNothing);
      expect((await book(app)).repeats.single.until, dec29);
      expect((await goal(app, 'trip')).monthly, 300000, reason: 'it is free for the car now');
    });

    testWidgets('money of the bank account goes to where the goal is kept', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, _) async {
          await goals.save(trip());
          await goals.put(trip(), 1000000, dec29);
        },
      );
      await app.tap('add-goal');
      await app.type('name', 'Car');
      await app.type('goal-target', '6 lakh');
      await app.tapText('I choose the amount');
      await app.type('goal-monthly', '10000');
      expect(textOf('bank-free'), '₹50,000 is in your bank account, and ₹10,000 of it is set aside for other goals. ₹40,000 is free.');
      await app.tapText('Somewhere else');
      await app.type('goal-there', '5000');
      await app.type('goal-bank', '15000');
      // The trip is reached in October 2027 and gives its 5,000. Until then the car has 1,20,000, and 32 months of 15,000 follow.
      expect(textOf('outcome'), 'June 2030');
      await app.tapText('Save');
      final g = (await goalBook(app)).goals.last;
      expect(await there(app, g.id), 2000000);
      final e = (await book(app)).entries.single;
      expect((e.kind, e.amount, e.title), (Kind.saved, 1500000, 'Saved for Car'));
      expect((await balances(app)).available, 3500000);
    });
  });

  group('Closing a loan sooner', () {
    /// A payment that the owner entered in Money as an ordinary bill.
    final house = Repeat(
      id: 'house',
      title: 'House payment',
      category: 'bills',
      kind: Kind.spent,
      amount: 2000000,
      dayOfMonth: 7,
      month: m(2027, 1),
      since: Day.ymd(2027, 1, 1),
    );

    testWidgets('every recurring payment of Money is offered, and the first answer is for the EMIs alone', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (_, money) async {
          for (final r in [rent, house, emi(), salary()]) {
            await money.saveRepeat(r);
          }
        },
      );
      await app.tap('add-loan');
      expect(find.byKey(const ValueKey('emi-salary')), findsNothing);
      expect(
        tester.getCenter(find.byKey(const ValueKey('emi-emi'))).dx,
        lessThan(tester.getCenter(find.byKey(const ValueKey('emi-rent'))).dx),
        reason: 'EMIs come first',
      );
      await app.tap('emi-house');
      expect((fieldText('name'), fieldText('loan-emi')), ('House payment', '20,000'));
      expect(find.text('7 January 2027'), findsOneWidget);
      await app.type('loan-owed', '10 lakh');
      expect(textOf('alone'), 'With the EMIs alone: February 2031');
      expect(find.byKey(const ValueKey('outcome')), findsNothing);
      await app.tapText('Save');
      final l = (await goalBook(app)).goals.single as Loan;
      expect((l.repeat, l.extra, l.by), ('house', 0, null));
      final r = (await book(app)).repeats.firstWhere((r) => r.id == 'house');
      expect((r.category, r.until), ('bills', Day.ymd(2031, 2, 7)));
      expect(textOf('need-${l.id}'), 'EMI ₹20,000');
    });

    testWidgets('with an EMI that went out today is not counted twice', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (_, money) async {
          await money.saveRepeat(emi(day: 29));
          await money.enterDue(dec29);
        },
      );
      expect((await book(app)).entries, hasLength(1));
      await app.tap('add-loan');
      await app.tap('emi-emi');
      await app.type('loan-owed', '30000');
      expect(textOf('alone'), 'With the EMIs alone: February 2027');
      await app.tapText('Save');
      final s = (await goalPlan(app)).all.single;
      expect((s.amount, textOf('date-${s.goal.id}')), (3000000, 'February 2027'));
    });

    testWidgets('by a month, in three ways', (tester) async {
      final app = await open(tester, askDay: 2, prepare: (_, money) => money.saveRepeat(house));
      await app.tap('add-loan');
      await app.tap('emi-house');
      await app.type('loan-owed', '10 lakh');
      await app.tapText('By a month I choose');
      await app.tapText('Save');
      expect(find.text('Choose the month it should be closed in'), findsOneWidget);
      await app.tap('goal-by');
      await app.tap('year-after');
      await app.tap('pick-month-${m(2028, 12)}');
      // 24 EMIs are 4,80,000. The other 5,20,000 are saved in 24 months.
      for (final way in ['month', 'year', 'end']) {
        expect(textOf('way-$way-main'), '₹21,667 a month', reason: way);
      }
      expect(textOf('outcome'), '₹21,667 a month on top of the EMI');
      expect(textOf('outcome-more'), 'Closed in December 2028, 2 years 2 months sooner.');
      await app.type('pot-rate', '6.5');
      expect(textOf('way-month-main'), '₹21,667 a month');
      expect(rupeesOf('way-year-main'), inExclusiveRange(20900, 21100));
      expect(rupeesOf('way-end-main'), inExclusiveRange(20000, rupeesOf('way-year-main')));
      await app.tap('way-year');
      expect(textOf('outcome'), '${textOf('way-year-main')} on top of the EMI');
      expect(textOf('way-year-more'), contains('every January'));
      final shown = rupeesOf('way-year-main');
      await app.tapText('Save');
      final l = (await goalBook(app)).goals.single as Loan;
      expect((l.payBy, l.potRate, l.by, l.extra ~/ 100), (PayBy.year, 6500, m(2028, 12), shown));
      expect(textOf('need-${l.id}'), 'EMI ₹20,000, and ${rupees(l.extra)} a month into an RD');
      expect(textOf('date-${l.id}'), 'December 2028');
      await app.tap('open-${l.id}');
      expect(find.text('With the EMIs alone'), findsOneWidget);
      expect(find.text('February 2031'), findsOneWidget);
      // It is as it was when nothing is changed.
      await app.tap('goal-change');
      expect(textOf('outcome'), startsWith(rupees(l.extra)));
      await app.tapText('Save');
      expect(
        (await goalBook(app)).goals.single,
        isA<Loan>().having((x) => x.extra, 'extra', l.extra).having((x) => x.payBy, 'way', PayBy.year),
      );
    });

    testWidgets('counts on money that gets free, and says what it would be without that', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await money.saveRepeat(salary());
          await money.saveRepeat(house);
          await goals.save(trip(monthly: 2000000));
        },
      );
      await app.tap('add-loan');
      await app.tap('emi-house');
      await app.type('loan-owed', '10 lakh');
      await app.tapText('By a month I choose');
      await app.tap('goal-by');
      await app.tap('year-after');
      await app.tap('pick-month-${m(2028, 12)}');
      // The trip is reached in March 2027. From April on its 20,000 go into the loan: 21 times by then.
      expect(textOf('outcome'), '₹4,167 a month on top of the EMI');
      expect(textOf('outcome-more'), contains('Without freed money it would be ₹21,667.'));
      await app.tap('goal-by');
      await app.tap('year-after');
      await app.tap('pick-month-${m(2029, 6)}');
      expect(textOf('outcome'), 'Nothing on top is needed');
      expect(
        textOf('outcome-more'),
        'Closed in March 2029, 1 year 11 months sooner, thanks to freed money. Without freed money it would be ₹13,334.',
      );
      expect(find.byKey(const ValueKey('way-month')), findsNothing, reason: 'there is nothing to choose');
      await app.tapText('With an amount I choose');
      await app.type('loan-extra', '20000');
      expect(textOf('way-month-main'), textOf('outcome'), reason: 'both count the same money');
    });

    testWidgets('with an amount, and with money of the bank account at once', (tester) async {
      final app = await open(tester, prepare: (_, money) => money.saveRepeat(house));
      await app.tap('add-loan');
      await app.tap('emi-house');
      await app.type('loan-owed', '10 lakh');
      await app.type('rate', '12');
      final alone = textOf('alone');
      await app.type('loan-now', '50000');
      final most = textOf('outcome-more');
      await app.type('loan-now', '60000');
      expect(find.text('Only ₹50,000 is free.'), findsOneWidget);
      expect(textOf('outcome-more'), most, reason: 'nothing is promised with money that is not there');
      await app.type('loan-now', '40000');
      expect(textOf('outcome'), startsWith('Closed in '));
      expect(textOf('outcome-more'), allOf(contains('sooner'), contains('less interest')));
      await app.tapText('With an amount I choose');
      await app.type('loan-extra', '10000');
      expect(textOf('way-month-main'), startsWith('Closed in '));
      expect(textOf('alone'), alone, reason: 'that is without all of it');
      await app.tapText('Save');
      expect(find.text('Write a day from 1 to 31.'), findsNothing);
      final l = (await goalBook(app)).goals.single as Loan, e = (await book(app)).entries.single;
      expect((l.extra, l.by, l.start), (1000000, null, 100000000));
      expect((e.kind, e.amount, e.title), (Kind.spent, 4000000, 'Extra for House payment'));
      expect((await goalPlan(app)).all.single.amount, 96000000);
    });

    testWidgets('that is not possible with what is left names the earliest month', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          for (final r in [rent, house, salary()]) {
            await money.saveRepeat(r);
          }
          await goals.setEveryday(3300000);
        },
      );
      await app.tap('add-loan');
      await app.tap('emi-house');
      await app.type('loan-owed', '10 lakh');
      await app.tapText('By a month I choose');
      await app.tap('goal-by');
      await app.tap('year-after');
      await app.tap('pick-month-${m(2028, 12)}');
      // 10,000 is left. With the EMI that is 30,000 a month, so 34 months.
      expect(textOf('outcome'), 'December 2028 is not possible with what is left.');
      expect(textOf('outcome-more'), 'With all of that, October 2029 is the earliest.');
      await app.tap('take-earliest');
      expect(textOf('outcome'), endsWith(' a month on top of the EMI'));
      await app.tapText('Save');
      expect((await goalBook(app)).goals.single.by, m(2029, 10));
    });

    testWidgets('can get another payment of Money, and the old one goes on', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await money.saveRepeat(house);
          await goals.save(laptop(), emi: emi());
        },
      );
      expect((await book(app)).repeats.firstWhere((r) => r.id == 'emi').until, Day.ymd(2028, 12, 5));
      await app.tap('open-laptop');
      await app.tap('goal-change');
      await app.tap('emi-house');
      expect((fieldText('name'), fieldText('loan-emi')), ('Laptop loan', '20,000'));
      expect(textOf('alone'), 'With the EMIs alone: June 2028');
      await app.tapText('Save');
      expect(textOf('goal-date'), 'June 2028');
      final all = {for (final r in (await book(app)).repeats) r.id: r.until};
      expect(all, {'emi': null, 'house': Day.ymd(2028, 6, 7)});
    });
  });

  group('An RD for a loan', () {
    /// 12 months were answered with yes, so the RD that began in December 2025 is over.
    Future<App> start(WidgetTester tester) => open(
      tester,
      askDay: 2,
      prepare: (goals, _) async {
        await goals.save(
          laptop(from: Day.ymd(2025, 12, 1), extra: 500000).copyWith(payBy: PayBy.year),
          emi: emi(),
        );
        final asks = (await goals.plan(dec29)).asks;
        await goals.answerAll(asks.take(12).toList(), askDay: 2);
      },
    );
    const card = '💻 The RD for Laptop loan is over, with ₹60,000 in it. Did you pay that into the loan?';

    testWidgets('that is over is asked about before the next one begins', (tester) async {
      final app = await start(tester);
      expect(find.text(card), findsOneWidget);
      expect(find.textContaining('Did you put'), findsNothing);
      await app.tap('open-laptop');
      expect(find.text('₹60,000 since December 2025'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await app.settle();
      await app.tapText('Yes');
      expect(find.textContaining('Saved. Laptop loan'), findsOneWidget);
      expect((await goalPlan(app)).all.single.amount, 30000000);
      expect(find.textContaining('Did you put ₹5,000 into the RD for Laptop loan?'), findsOneWidget);
      await app.tapText('Undo');
      expect(find.text(card), findsOneWidget);
      expect((await goalPlan(app)).all.single.amount, 36000000);
    });

    testWidgets('can give other amounts', (tester) async {
      final app = await start(tester);
      await app.tapText('Other amounts');
      expect((fieldText('back-amount'), fieldText('paid-amount')), ('60,000', '60,000'));
      await app.type('back-amount', '61500');
      await app.type('paid-amount', '62000');
      expect(find.text('That is more than came back.'), findsOneWidget);
      await app.type('paid-amount', '61500');
      await app.tapText('Save');
      expect((await goalPlan(app)).all.single.amount, 29850000);
      expect([for (final e in (await book(app)).entries.take(2)) (e.kind, e.amount)], [(Kind.spent, 6150000), (Kind.taken, 6150000)]);
    });

    testWidgets('can wait until next month', (tester) async {
      final app = await start(tester);
      await app.tapText('Not yet');
      expect(find.text(card), findsNothing);
      expect(find.text('The app asks again in January.'), findsOneWidget);
      expect(find.textContaining('Did you put ₹5,000 into the RD'), findsOneWidget);
      await app.tapText('Undo');
      expect(find.text(card), findsOneWidget);
    });
  });

  group('Where the money is', () {
    testWidgets('in the bank account: the balance stays and Money says what is set aside', (tester) async {
      final app = await open(tester, askDay: 2);
      await app.tap('add-goal');
      await app.type('name', 'Car');
      await app.type('goal-target', '600000');
      await app.tapText('I choose the amount');
      await app.type('goal-monthly', '12500');
      await app.type('goal-bank', '50000');
      final most = textOf('outcome');
      await app.type('goal-bank', '6 lakh');
      expect(find.text('Only ₹50,000 is free.'), findsOneWidget);
      expect(textOf('outcome'), most, reason: 'nothing is promised with money that is not there');
      await app.type('goal-bank', '20000');
      expect(textOf('bank-free'), '₹50,000 is in your bank account. Take as much of it as you like.');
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
    testWidgets('shows where the salary goes, and what is left for goals', (tester) async {
      await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await life(goals, money);
          await goals.save(car(by: m(2028, 12), monthly: 2500000));
        },
      );
      expect(
        [
          for (final key in ['in', 'emis', 'others', 'everyday', 'left', 'goals', 'free']) textOf('each-$key'),
        ],
        ['₹85,000', '−₹15,000', '−₹22,000', '−₹18,000', '₹30,000', '−₹25,000', '₹5,000'],
      );
      expect(textOf('everyday-from'), 'Your own guess, until Money knows a whole month.');
    });

    testWidgets('takes what was really spent, and the dates move when that gets more', (tester) async {
      Future<App> spending(int november, int december) async {
        await tester.pumpWidget(const SizedBox());
        return open(
          tester,
          askDay: 2,
          prepare: (goals, money) async {
            await money.saveAccounts(Accounts(from: Day.ymd(2026, 10, 1), bank: 5000000));
            await life(goals, money);
            await goals.save(car(by: m(2028, 12), monthly: 2500000));
            await money.save(spent('o', 'Shopping', 16000, month: 10));
            await money.save(spent('n', 'Shopping', november, month: 11));
            await money.save(spent('d', 'Shopping', december));
          },
        );
      }

      await spending(20000, 9000);
      expect((textOf('each-everyday'), textOf('everyday-from')), ('−₹18,000', 'The average of October and November.'));
      expect(textOf('date-car'), 'December 2028');
      expect(find.byKey(const ValueKey('note-car')), findsNothing);
      final app = await spending(20000, 30000);
      expect((textOf('each-everyday'), textOf('everyday-from')), ('−₹30,000', 'So far in December. The average before was ₹18,000.'));
      expect((textOf('each-left'), textOf('each-free')), ('₹18,000', '−₹7,000'));
      expect(textOf('each-short'), 'Your goals need ₹7,000 a month more than is left. Their dates are later until that changes.');
      // 24 months with 18,000 are 4,32,000. Then the laptop is paid, and 33,000 a month are left.
      expect((textOf('date-car'), textOf('note-car')), ('June 2029', '6 months after your wish, December 2028'));
      await app.tap('open-car');
      expect(
        find.textContaining('6 months later than you wished. December 2028 is not possible with what is left. The earliest is June 2029.'),
        findsOneWidget,
      );
      await app.tapText('Another date');
      expect(textOf('outcome'), 'December 2028 is not possible with what is left.');
      // A new name alone can still be saved.
      await app.type('name', 'Red car');
      await app.tapText('Save');
      final g = (await goalBook(app)).goals.firstWhere((g) => g.id == 'car') as Saving;
      expect((g.name, g.monthly, g.by), ('Red car', 2500000, m(2028, 12)));
    });

    testWidgets('lets the owner guess what life costs, as long as Money cannot know it', (tester) async {
      final app = await open(
        tester,
        askDay: 2,
        prepare: (goals, money) async {
          await money.saveRepeat(salary());
          await goals.save(car());
        },
      );
      expect(textOf('everyday-from'), 'Money has no whole month yet. Write what you usually spend.');
      await app.tap('everyday-guess');
      await app.type('goal-amount', '18000');
      await app.tapText('Save');
      expect((textOf('each-everyday'), textOf('each-left')), ('−₹18,000', '₹67,000'));
      await app.tap('everyday-guess');
      expect(fieldText('goal-amount'), '18,000');
      await app.tap('goal-amount-remove');
      expect((await goalBook(app)).rough, isNull);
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
