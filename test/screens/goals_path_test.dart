import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/goals/rules/forecast.dart';
import 'package:dear_day/goals/rules/goal.dart';
import 'package:dear_day/goals/store.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:dear_day/money/store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'goals_checks.dart';
import 'harness.dart';
import 'money_checks.dart';

int _m(int month) => monthOf(Day.ymd(2027, month, 1));
Repeat _repeat(String id, String title, String category, Kind kind, int rupees, int day) => Repeat(
  id: id,
  title: title,
  category: category,
  kind: kind,
  amount: rupees * 100,
  dayOfMonth: day,
  month: _m(7),
  since: Day.ymd(2027, 7, day),
);

/// What the owner described, from the first goal to the day the loan is closed. The check on the emulator does the same.
void main() => testWidgets('a loan closed by an RD and a car, over two months', (tester) async {
  final app = await startApp(
    tester,
    size: tablet,
    samples: false,
    now: DateTime(2027, 6, 15, 10),
    prepare: (db) async {
      final money = MoneyStore(db);
      await money.saveAccounts(Accounts(from: Day.ymd(2027, 6, 15), bank: 5000000));
      await money.saveRepeat(_repeat('salary', 'Salary', salaryCategory, Kind.income, 85000, 1));
      await money.saveRepeat(_repeat('emi', 'Laptop EMI', loanCategory, Kind.spent, 15000, 5));
      await money.saveRepeat(_repeat('rent', 'Rent', 'rent', Kind.spent, 25000, 3));
    },
  );
  Future<GoalPlan> plan() async => (await tester.runAsync(() => GoalStore(app.db).plan(Day.of(app.now))))!;
  Future<String> state() async {
    final p = await plan(), f = p.forecast();
    return [
      for (final s in p.all)
        '${s.goal.name} ${(s.goal is Loan ? s.amount : s.there) ~/ 100} ${s.pot ~/ 100} ${f.of(s.goal.id).reached == null ? 'done' : f.of(s.goal.id).reached! % 12 + 1}',
    ].join(', ');
  }

  Future<void> on(int month, int day) async {
    app.now = DateTime(2027, month, day, 9, 30);
    await tester.pump(const Duration(minutes: 1, seconds: 1));
    await app.settle();
  }

  await openGoals(app);
  await app.tap('add-loan');
  await app.tap('emi-emi');
  await app.type('name', 'Laptop loan');
  await app.type('loan-owed', '60000');
  expect(textOf('alone'), 'With the EMIs alone: October 2027');
  await app.tapText('By a month I choose');
  await app.tap('goal-by');
  await app.tap('year-before');
  await app.tap('pick-month-${_m(8)}');
  await app.type('goal-usual', '15000');
  await app.tap('way-end');
  expect(textOf('outcome'), '₹15,000 a month on top of the EMI');
  expect(textOf('outcome-more'), 'Closed in August 2027, 2 months sooner. ₹15,000 a month is still free after that.');
  await app.tapText('Save');

  await app.tap('add-goal');
  await app.type('name', 'Car');
  await app.type('goal-target', '100000');
  await app.tap('goal-by');
  await app.tap('year-before');
  await app.tap('pick-month-${_m(8)}');
  expect(textOf('outcome'), 'August 2027 is not possible with what is left.');
  await app.tap('take-earliest');
  expect(textOf('outcome'), '₹10,000 a month');
  expect(textOf('outcome-more'), 'Together with freed money. Without that it would be ₹35,000. ₹5,000 a month is still free after that.');
  await app.tapText('Save');
  expect(await state(), 'Laptop loan 60000 0 8, Car 0 0 10');

  // Spending more moves the car, and the page says why.
  await openMoney(app);
  await app.tap('speak');
  await app.type('sentence', '30000 for shoes by credit card');
  await app.tapText('Check it');
  await app.tapText('Save');
  await openGoals(app);
  expect(await state(), 'Laptop loan 60000 0 8, Car 0 0 12');
  expect(textOf('everyday-from'), 'So far in June. Your own guess was ₹15,000.');
  expect(find.text('Change it'), findsOneWidget);
  expect(textOf('each-short'), 'Your goals need ₹10,000 a month more than is left. Their dates are later until that changes.');

  await on(7, 1);
  await app.tapText('Yes to all of them');
  expect(await state(), 'Laptop loan 60000 15000 8, Car 10000 0 10');
  await on(7, 5);
  expect(await state(), 'Laptop loan 45000 15000 8, Car 10000 0 10', reason: 'the EMI counts by itself');
  await on(8, 1);
  await app.tapText('Yes to all of them');
  await on(8, 5);
  expect(find.text('🏦 The RD for Laptop loan is over, with ₹30,000 in it. Did you pay that into the loan?'), findsOneWidget);
  await app.tapText('Yes');
  expect(find.text('🎉 Laptop loan is paid back. ₹30,000 a month goes on to Car.'), findsOneWidget);
  // The last EMI is over, and what it frees is meant for the car.
  expect((textOf('each-left'), textOf('each-goals'), textOf('each-free')), ('₹45,000', '−₹40,000', '₹5,000'));
  expect(find.byKey(const ValueKey('each-short')), findsNothing);
  expect(find.text('Freed money goes to Car'), findsOneWidget);

  await on(9, 5);
  expect(find.text('🚗 Did you save ₹40,000 for Car? ₹30,000 of it is freed money.'), findsOneWidget);
  final book = (await tester.runAsync(() => MoneyStore(app.db).read()))!;
  expect(book.entries.where((e) => e.repeat == 'emi'), hasLength(2), reason: 'the EMI stopped with the loan');
});
