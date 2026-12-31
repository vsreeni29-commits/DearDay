import 'package:dear_day/app/controls.dart';
import 'package:dear_day/app/home.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/db/database.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:dear_day/core/speech.dart';
import 'package:dear_day/money/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'checks.dart';
import 'harness.dart';

final dec29 = Day.ymd(2026, 12, 29);

Future<void> openMoney(App app) => app.tap(find.byKey(const ValueKey('rail-Money')).evaluate().isEmpty ? 'tab-Money' : 'rail-Money');

Future<Book> book(App app) async => (await app.tester.runAsync(() => MoneyStore(app.db).read()))!;
Future<Balances> balances(App app, [Day? day]) async {
  final b = await book(app);
  return balancesOn(b.accounts, b.entries, day ?? dec29);
}

/// "29 Lunch 25000 card food 780"
Future<List<String>> entries(App app) async => [
  for (final e in (await book(app)).entries)
    '${e.day.dayOfMonth} ${e.title} ${e.kind == Kind.spent ? '' : '${e.kind.name} '}${e.amount} ${e.side.name} ${e.category} ${e.minute ?? '-'}',
];

/// ₹50,000 in the bank, ₹10,000 owed on a card that allows ₹1,00,000, due on the 5th, since 1 December.
Future<void> accounts(AppDatabase db) =>
    MoneyStore(db).saveAccounts(Accounts(from: Day.ymd(2026, 12, 1), bank: 5000000, owed: 1000000, limit: 10000000, dueDay: 5));

Repeat salary({int day = 1, Day? since}) => Repeat(
  id: 'salary',
  title: 'Salary',
  category: salaryCategory,
  kind: Kind.income,
  amount: 8500000,
  dayOfMonth: day,
  month: monthOf(dec29),
  since: since ?? dec29,
);

Entry spent(
  String id,
  String title,
  int rupees, {
  int day = 20,
  String category = 'food',
  Side side = Side.debit,
  int month = 12,
  int? minute,
}) => Entry(
  id: id,
  day: Day.ymd(2026, month, day),
  minute: minute,
  kind: Kind.spent,
  amount: rupees * 100,
  side: side,
  category: category,
  title: title,
);

/// The words of the text with this [key].
String textOf(String key) => (find.byKey(ValueKey(key)).evaluate().single.widget as Text).data!;
String fieldText(String key) => (find.byKey(ValueKey(key)).evaluate().single.widget as TextField).controller!.text;

void moneyLayoutTests(Map<String, Size> sizes) {
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      Future<App> start(WidgetTester tester, {bool samples = true, bool speech = false}) async {
        final app = await startApp(tester, size: size, textScale: scale, samples: samples, speech: speech, now: tuesday(19, 30));
        await openMoney(app);
        return app;
      }

      /// Checks everything that scrolls within [of] from its top to its end.
      Future<void> through(App app, Finder of, {int pages = 30}) async {
        final lists = find.descendant(
          of: of,
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down && w.restorationId != 'editable',
          ),
        );
        await check(app.tester);
        for (var n = 0; n < lists.evaluate().length; n++) {
          final at = app.tester.state<ScrollableState>(lists.at(n)).position;
          for (var i = 0; i < pages && at.pixels < at.maxScrollExtent - 1; i++) {
            at.jumpTo((at.pixels + at.viewportDimension * .8).clamp(0, at.maxScrollExtent));
            await app.settle();
            await check(app.tester);
          }
          at.jumpTo(0);
          await app.settle();
        }
      }

      testWidgets('$name, text x$scale: the month, searching and an earlier month', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester);
        await through(app, find.byType(Home), pages: 9);
        await app.type('money-search', 'shopping');
        await through(app, find.byType(Home), pages: 3);
        await app.type('money-search', 'nothing like it');
        await check(tester);
        await app.tap('clear-search');
        for (final which in ['show-in', 'show-out', 'show-all']) {
          await app.tap(which);
          await check(tester);
        }
        await app.tap('month-${Day.ymd(2026, 8, 1).number}');
        await check(tester);
        expect(find.byKey(const ValueKey('this-month')), findsOneWidget);
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: before anything was entered', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester, samples: false);
        await through(app, find.byType(Home));
        await app.tap('set-up-money');
        await through(app, find.byType(Panel));
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: every form', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester, speech: true);
        await app.tap('speak');
        app.speech.hear(const Loudness(1));
        app.speech.hear(const Words('one thousand two hundred and fifty for shoes yesterday evening'));
        await app.settle();
        await through(app, find.byType(Panel));
        app.speech.hear(const Trouble(SpeechTrouble.noPackage));
        await app.settle();
        await check(tester);
        await app.type('sentence', '1,250 for running shoes yesterday at half past six in the evening');
        await app.tapText('Check it');
        await through(app, find.byType(Panel));
        await app.tap('change-categories');
        await through(app, find.byType(Panel).last);
        await app.tap('edit-category-food');
        await through(app, find.byType(Panel).last);
        for (var i = 0; i < 3; i++) {
          await tester.binding.handlePopRoute();
          await app.settle();
        }
        for (final which in ['add-money-in', 'change-balances', 'money-filter']) {
          await app.tap(which);
          await through(app, find.byType(Panel));
          if (which == 'money-filter') break;
          await tester.binding.handlePopRoute();
          await app.settle();
        }
        await tester.binding.handlePopRoute();
        await app.settle();
        await app.tap('add-repeat');
        await through(app, find.byType(Panel));
        handle.dispose();
      }, variant: platformOf(name));
    }
  }
}
