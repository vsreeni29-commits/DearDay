import 'package:dear_day/app/controls.dart' show PillChoice, notStored;
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/speech.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:dear_day/money/store.dart';
import 'package:dear_day/money/ui/summary.dart' show useColours;
import 'package:dear_day/theme/sky.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'checks.dart' show contrast;
import 'harness.dart';
import 'keyboard_test.dart' show raiseKeyboard;
import 'money_checks.dart';

void main() {
  Future<App> open(
    WidgetTester tester, {
    DateTime? now,
    bool speech = false,
    bool begun = true,
    Future<void> Function(MoneyStore store)? prepare,
    Size size = squareTablet,
  }) async {
    final app = await startApp(
      tester,
      size: size,
      samples: false,
      speech: speech,
      now: now ?? tuesday(14, 30),
      prepare: (db) async {
        if (begun) await accounts(db);
        await prepare?.call(MoneyStore(db));
      },
    );
    await openMoney(app);
    return app;
  }

  Future<void> sentence(App app, String words) async {
    await app.tap('speak');
    await app.type('sentence', words);
    await app.tapText('Check it');
  }

  group('The first time', () {
    testWidgets('asks for the bank, the card and the salary, and shows what is there', (tester) async {
      final app = await open(tester, begun: false);
      await app.tap('set-up-money');
      await app.type('bank-now', '45,250.50');
      await app.type('card-now', '88000');
      await app.type('card-limit', '1 lakh');
      expect(find.text('₹12,000 is owed on the card.'), findsOneWidget);
      await app.type('card-due-day', '5');
      await app.type('salary', '85000');
      await app.type('payday', '1');
      await app.tapText('Save');
      expect((textOf('available'), textOf('credit-left')), ('₹45,250.50', '₹88,000'));
      final b = await book(app);
      expect((b.accounts.from, b.accounts.limit, b.accounts.dueDay), (dec29, 10000000, 5));
      expect(b.entries, isEmpty, reason: 'the salary of 1 December is in the balance already');
      expect(b.next(b.repeats.single, dec29)!.day, Day.ymd(2027, 1, 1));
      expect(app.reminders.asked, 0, reason: 'they were allowed already');
      expect(app.reminders.waiting.single.at, DateTime(2027, 1, 2, 9));
    });

    testWidgets('everything may be left out, and an entry can be made all the same', (tester) async {
      final app = await open(tester, begun: false);
      await app.tap('set-up-money');
      await app.type('bank-now', '500');
      await app.tapText('Save');
      expect(textOf('available'), '₹500');
      expect(find.byKey(const ValueKey('credit-left')), findsNothing);
      await sentence(app, '200 for lunch by debit card');
      await app.tapText('Save');
      expect(textOf('available'), '₹300');
    });

    testWidgets('with only the limit written, the card goes down with every use of it', (tester) async {
      final app = await open(tester, begun: false);
      await app.tap('set-up-money');
      await app.type('bank-now', '50000');
      await app.type('card-limit', '40000');
      await app.tapText('Save');
      expect(textOf('credit-left'), '₹40,000');
      await sentence(app, '30 for snacks by credit card');
      await app.tapText('Save');
      expect((textOf('available'), textOf('credit-left')), ('₹50,000', '₹39,970'));
    });

    testWidgets('with only what is available written, it goes down the same way', (tester) async {
      final app = await open(tester, begun: false);
      await app.tap('set-up-money');
      await app.type('card-now', '40000');
      expect(find.textContaining('starts with nothing owed'), findsOneWidget);
      await app.tapText('Save');
      await sentence(app, '30 for snacks by credit card');
      await app.tapText('Save');
      expect(textOf('credit-left'), '₹39,970');
      expect(find.text('Add your bank balance'), findsOneWidget);
    });

    testWidgets('a card set up with only its limit before this was corrected counts everything since then', (tester) async {
      await open(
        tester,
        begun: false,
        prepare: (s) async {
          await s.saveAccounts(Accounts(from: Day.ymd(2026, 12, 1), bank: 5000000, limit: 4000000));
          await s.save(spent('a', 'Snacks', 30, side: Side.card));
          await s.save(spent('b', 'Snacks', 25, side: Side.card));
        },
      );
      expect(textOf('credit-left'), '₹39,945');
      expect(find.text('₹55 owed of ₹40,000'), findsOneWidget);
    });

    testWidgets('the card can be put right, and saving without a change changes nothing', (tester) async {
      final app = await open(tester, prepare: (s) => s.save(spent('a', 'Shoes', 2000, side: Side.card)));
      expect(textOf('credit-left'), '₹88,000');
      await app.tap('change-balances');
      expect((fieldText('card-now'), fieldText('card-limit')), ('88,000', '1,00,000'));
      await app.tapText('Save');
      expect((await balances(app)).owed, 1200000);
      await app.tap('change-balances');
      await app.type('card-now', '80000');
      expect(find.text('₹20,000 is owed on the card.'), findsOneWidget);
      await app.tapText('Save');
      expect((textOf('credit-left'), textOf('available')), ('₹80,000', '₹50,000'));
      await app.tap('change-balances');
      await app.type('card-now', '110000');
      expect(find.textContaining('₹10,000 more than the limit'), findsOneWidget);
    });

    testWidgets('a card of which only the owed amount is known keeps it', (tester) async {
      final app = await open(
        tester,
        begun: false,
        prepare: (s) => s.saveAccounts(Accounts(from: Day.ymd(2026, 12, 1), bank: 5000000, owed: 700000)),
      );
      expect(find.text('₹7,000 owed'), findsOneWidget);
      await app.tap('change-balances');
      await app.tapText('Save');
      expect((await balances(app)).owed, 700000);
    });

    testWidgets('a card can be taken away again', (tester) async {
      final app = await open(tester);
      await app.tap('change-balances');
      await app.type('card-now', '');
      await app.type('card-limit', '');
      await app.tapText('Save');
      expect(find.text('Add your credit card'), findsOneWidget);
    });

    testWidgets('something that cannot be an amount or a day is told and not saved', (tester) async {
      final app = await open(tester, begun: false);
      await app.tap('set-up-money');
      await app.type('bank-now', 'much');
      await app.type('card-due-day', '40');
      await app.tapText('Save');
      expect(find.textContaining('Write an amount'), findsWidgets);
      expect(find.textContaining('from 1 to 31'), findsOneWidget);
      expect((await book(app)).accounts.from, isNull);
    });

    testWidgets('below the balance stands what came in and what was used by debit in the month', (tester) async {
      final app = await open(
        tester,
        prepare: (s) async {
          await s.saveRepeat(salary(since: Day.ymd(2026, 12, 1)));
          await s.save(spent('a', 'Shoes', 2000));
          await s.save(spent('b', 'Books', 700, side: Side.card));
          await s.save(spent('c', 'Rent', 9000, month: 11));
        },
      );
      expect((textOf('month-in'), textOf('month-debit')), ('₹85,000', '₹2,000'));
      expect(find.text('Money in, December'), findsOneWidget);
      await app.tap('month-${Day.ymd(2026, 11, 1).number}');
      expect((textOf('month-in'), textOf('month-debit')), ('₹0', '₹9,000'));
      expect(find.text('Used by debit, November'), findsOneWidget);
      expect(textOf('available'), '₹1,33,000', reason: 'the balance is always the one of today');
    });

    testWidgets('a balance that is not right can be put right, and the entries stay', (tester) async {
      final app = await open(tester, prepare: (s) => s.save(spent('a', 'Shoes', 2000)));
      expect(textOf('available'), '₹48,000');
      await app.tap('change-balances');
      expect(fieldText('bank-now'), '48,000');
      await app.type('bank-now', '47500');
      await app.tapText('Save');
      expect(textOf('available'), '₹47,500');
      expect(await entries(app), ['20 Shoes 200000 debit food -']);
    });
  });

  group('The balance on every entry', () {
    /// What stands in small letters below an entry.
    String closing(String id) => textOf('closing-$id');

    testWidgets("the owner's example: 20 by credit card, then 30 by debit", (tester) async {
      final app = await open(tester);
      await sentence(app, '20 for tea by credit card');
      await app.tapText('Save');
      await sentence(app, '30 for bus by debit card');
      await app.tapText('Save');
      final [bus, tea] = (await book(app)).entries;
      expect(closing(bus.id), 'Closing balance ₹49,970, was ₹50,000');
      expect(closing(tea.id), 'Closing balance ₹89,980, was ₹90,000');
      expect((textOf('available'), textOf('credit-left')), ('₹49,970', '₹89,980'));
    });

    testWidgets('changing or deleting an older one moves every later one', (tester) async {
      final app = await open(
        tester,
        prepare: (s) async {
          await s.save(spent('a', 'Shoes', 2000));
          await s.save(spent('b', 'Books', 500, day: 22));
        },
      );
      expect(closing('b'), 'Closing balance ₹47,500, was ₹48,000');
      await app.tap('entry-a');
      await app.type('amount', '1000');
      await app.tapText('Save');
      expect((closing('a'), closing('b')), ('Closing balance ₹49,000, was ₹50,000', 'Closing balance ₹48,500, was ₹49,000'));
    });

    testWidgets('a card bill shows the bank and the card, and what is to come shows none', (tester) async {
      await open(
        tester,
        size: const Size(1400, 1800),
        prepare: (s) async {
          await s.save(Entry(id: 'bill', day: Day.ymd(2026, 12, 5), kind: Kind.bill, amount: 400000, category: billCategory));
          await s.save(spent('later', 'Shoes', 2000, day: 31));
          await s.save(spent('old', 'Rent', 9000, month: 11));
        },
      );
      expect(closing('bill'), 'Closing balance ₹46,000, was ₹50,000\nAvailable on the card ₹94,000, was ₹90,000');
      expect(find.byKey(const ValueKey('closing-later')), findsNothing);
    });

    testWidgets('it stays true while searching', (tester) async {
      final app = await open(
        tester,
        prepare: (s) async {
          await s.save(spent('a', 'Shoes', 2000));
          await s.save(spent('b', 'Books', 500, day: 22));
        },
      );
      await app.type('money-search', 'books');
      expect(closing('b'), 'Closing balance ₹47,500, was ₹48,000');
    });
  });

  group('Money in and money out', () {
    Future<App> month(WidgetTester tester, {Size size = squareTablet}) => open(
      tester,
      size: size,
      prepare: (s) async {
        await s.save(spent('shoes', 'Shoes', 2000, side: Side.card, day: 21));
        await s.save(spent('books', 'Books', 700, day: 22));
        await s.save(
          Entry(id: 'pay', day: Day.ymd(2026, 12, 1), kind: Kind.income, amount: 8500000, category: salaryCategory, title: 'Salary'),
        );
        await s.save(
          Entry(id: 'back', day: dec29, kind: Kind.refund, amount: 50000, side: Side.card, category: 'shopping', title: 'Socks'),
        );
        await s.save(Entry(id: 'bill', day: Day.ymd(2026, 12, 5), kind: Kind.bill, amount: 400000, category: billCategory));
      },
    );
    List<String> shown() => [
      for (final id in ['back', 'books', 'shoes', 'bill', 'pay'])
        if (find.byKey(ValueKey('entry-$id'), skipOffstage: false).evaluate().isNotEmpty) id,
    ];

    testWidgets('any income is entered under its own button and goes to the bank', (tester) async {
      final app = await open(tester);
      await app.tap('add-money-in');
      expect(find.text('Paid with'), findsNothing);
      await app.type('amount', '4500');
      await app.type('what-for', 'Freelance logo');
      await app.tapText('Save');
      expect(await entries(app), ['29 Freelance logo income 450000 debit work 870']);
      expect((textOf('available'), textOf('month-in'), textOf('month-debit')), ('₹54,500', '₹4,500', '₹0'));
      expect(textOf('closing-${(await book(app)).entries.single.id}'), 'Closing balance ₹54,500, was ₹50,000');
      expect(find.text('+₹4,500'), findsOneWidget);
    });

    testWidgets('the form can still go the other way, and back', (tester) async {
      final app = await open(tester);
      await app.tap('add-money');
      expect(find.text('Paid with'), findsOneWidget);
      await app.tap('way-into');
      expect((find.text('Income').evaluate().length, find.text('Paid with').evaluate().length), (1, 0));
      await app.tapText('Money back');
      expect(find.text('Where did it go back to?'), findsOneWidget);
      await app.tap('way-out');
      expect(find.text('Paid with'), findsOneWidget);
      expect(find.text('Card bill paid'), findsOneWidget);
    });

    testWidgets('a spoken income is money in before it is saved', (tester) async {
      final app = await open(tester);
      await sentence(app, 'cash in 2000 from freelance work');
      expect(tester.widget<PillChoice>(find.byKey(const ValueKey('way-into'))).selected, isTrue);
      await app.tapText('Save');
      expect(await entries(app), ['29 Freelance work income 200000 debit work 870']);
    });

    testWidgets('the switch shows all, only money in or only money out, each with its total', (tester) async {
      final app = await month(tester, size: const Size(1400, 1800));
      expect(shown(), ['back', 'books', 'shoes', 'bill', 'pay']);
      expect((textOf('sum-in'), textOf('sum-out'), textOf('sum-bill')), ('Money in ₹85,500', 'Money out ₹2,700', 'Card bill ₹4,000'));
      expect((find.text('+₹85,000').evaluate().length, find.text('−₹700').evaluate().length), (1, 1));
      await app.tap('show-in');
      expect(shown(), ['back', 'pay']);
      expect(textOf('sum-in'), 'Money in ₹85,500');
      expect(find.byKey(const ValueKey('sum-out')), findsNothing);
      await app.tap('show-out');
      expect(shown(), ['books', 'shoes', 'bill']);
      expect((textOf('sum-out'), textOf('sum-bill')), ('Money out ₹2,700', 'Card bill ₹4,000'));
      expect(find.byKey(const ValueKey('sum-in')), findsNothing);
      await app.tap('show-all');
      expect(shown(), ['back', 'books', 'shoes', 'bill', 'pay']);
      expect(textOf('month-in'), '₹85,500', reason: 'the same number on both sides');
    });

    testWidgets('it works on a search too, and says when there is nothing', (tester) async {
      final app = await month(tester);
      await app.type('money-search', 'so');
      expect(shown(), ['back']);
      await app.tap('show-out');
      expect(shown(), isEmpty);
      expect(find.textContaining('Nothing fits'), findsOneWidget);
      await app.tap('clear-search');
      await app.tap('month-${Day.ymd(2026, 11, 1).number}');
      expect(find.textContaining('No money went out'), findsOneWidget);
      await app.tap('show-in');
      expect(find.textContaining('No money came in'), findsOneWidget);
    });

    testWidgets('an entry that was just saved is never hidden by the switch', (tester) async {
      final app = await month(tester);
      await app.tap('show-in');
      await sentence(app, '30 for bus by debit card');
      await app.tapText('Save');
      expect(find.text('Bus').hitTestable(), findsOneWidget);
      await app.tap('show-in');
      await sentence(app, 'received 500 from Ravi');
      await app.tapText('Other');
      await app.tapText('Save');
      expect(find.text('Bus'), findsNothing, reason: 'money in stays chosen while it shows what was saved');
    });

    testWidgets('what is still to come is listed but not counted', (tester) async {
      await open(tester, prepare: (s) => s.save(spent('later', 'Shoes', 2000, day: 31)));
      expect(textOf('sum-out'), 'Money out ₹0');
      expect(find.textContaining('To come'), findsOneWidget);
    });
  });

  group('The chart, month by month', () {
    double high(String bar, int month) =>
        find.byKey(ValueKey('$bar-${Day.ymd(2026, month, 1).number}'), skipOffstage: false).evaluate().isEmpty
        ? 0
        : (find.byKey(ValueKey('$bar-${Day.ymd(2026, month, 1).number}'), skipOffstage: false).evaluate().single.renderObject! as RenderBox)
              .size
              .height;
    Entry income(String id, int rupees, {int month = 12, int day = 1}) =>
        Entry(id: id, day: Day.ymd(2026, month, day), kind: Kind.income, amount: rupees * 100, category: salaryCategory, title: 'Salary');

    testWidgets('has two columns, money in and money out, with the credit card on top of debit', (tester) async {
      final app = await open(
        tester,
        prepare: (s) async {
          await s.save(income('pay', 8000));
          await s.save(income('before', 4000, month: 11));
          await s.save(spent('books', 'Books', 3000, day: 22));
          await s.save(spent('shoes', 'Shoes', 1000, side: Side.card, day: 21));
          await s.save(Entry(id: 'bill', day: Day.ymd(2026, 12, 5), kind: Kind.bill, amount: 90000, category: billCategory));
        },
      );
      final whole = high('bar-in', 12);
      expect(whole, greaterThan(100));
      expect(high('bar-out', 12), closeTo(whole / 2, .5), reason: 'the card bill is not added again');
      expect(high('bar-debit', 12) / high('bar-card', 12), closeTo(3, .01));
      expect((high('bar-in', 11), high('bar-out', 11)), (whole / 2, 0));
      Rect at(String bar) => tester.getRect(find.byKey(ValueKey('$bar-${Day.ymd(2026, 12, 1).number}')));
      expect(
        (at('bar-card').top, at('bar-debit').bottom),
        (at('bar-out').top, at('bar-in').bottom),
        reason: 'red above blue, on one ground',
      );
      expect(at('bar-debit').top - at('bar-card').bottom, 2);
      expect((at('bar-card').left, at('bar-card').width), (at('bar-debit').left, at('bar-in').width));
      expect(at('bar-in').right, lessThan(at('bar-out').left));

      expect((textOf('chart-in'), textOf('chart-out')), ('Money in ₹8,000', 'Money out ₹4,000'));
      expect((textOf('chart-debit'), textOf('chart-card')), ('Debit ₹3,000', 'Credit card ₹1,000'));
      expect(textOf('chart-out'), textOf('sum-out'), reason: 'the same number as above the list');
      expect(textOf('chart-more'), 'December: ₹4,000 more came in than went out');
      expect(textOf('chart-bill'), 'Debit is without the card bill of ₹900, because its purchases are counted already.');
      expect(find.bySemanticsLabel('December 2026: money in ₹8,000, money out ₹4,000, debit ₹3,000, credit card ₹1,000'), findsOneWidget);
      await app.tap('use-${Day.ymd(2026, 11, 1).number}');
      expect((textOf('chart-in'), textOf('chart-out')), ('Money in ₹4,000', 'Money out ₹0'), reason: 'pressing a month shows its numbers');
      expect(textOf('chart-more'), 'November: ₹4,000 more came in than went out');
    });

    testWidgets('shows at once when more goes out than came in', (tester) async {
      final app = await open(tester, prepare: (s) => s.save(income('pay', 3000)));
      expect((textOf('chart-more'), high('bar-out', 12)), ('December: ₹3,000 more came in than went out', 0));
      await sentence(app, '2000 for books by debit card');
      await app.tapText('Save');
      expect(textOf('chart-more'), 'December: ₹1,000 more came in than went out');
      expect(high('bar-out', 12) / high('bar-in', 12), closeTo(2 / 3, .01));
      await sentence(app, '1000 for shoes by credit card');
      await app.tapText('Save');
      expect(textOf('chart-more'), 'December: as much came in as went out');
      await sentence(app, '3000 for medicine by credit card');
      await app.tapText('Save');
      expect(textOf('chart-more'), 'December: ₹3,000 more went out than came in');
      expect(high('bar-in', 12) / high('bar-out', 12), closeTo(1 / 2, .01));
      expect(high('bar-card', 12) / high('bar-debit', 12), closeTo(2, .01));
    });

    testWidgets('what came back is money in and does not shrink what went out', (tester) async {
      await open(
        tester,
        prepare: (s) async {
          await s.save(spent('shoes', 'Shoes', 1000, side: Side.card, day: 21));
          await s.save(spent('books', 'Books', 200, day: 21));
          await s.save(
            Entry(
              id: 'back',
              day: Day.ymd(2026, 12, 22),
              kind: Kind.refund,
              amount: 40000,
              side: Side.card,
              category: 'shopping',
              title: 'Shoes',
            ),
          );
        },
      );
      expect((textOf('chart-in'), textOf('chart-out')), ('Money in ₹400', 'Money out ₹1,200'));
      expect((textOf('sum-in'), textOf('sum-out')), ('Money in ₹400', 'Money out ₹1,200'));
      expect(find.textContaining('83% of December went on the credit card'), findsOneWidget, reason: 'the share that the column shows');
    });

    testWidgets('a very small part can still be seen', (tester) async {
      await open(
        tester,
        prepare: (s) async {
          await s.save(income('pay', 90000));
          await s.save(spent('books', 'Books', 40000, day: 22));
          await s.save(spent('tea', 'Tea', 10, side: Side.card, day: 21));
        },
      );
      expect(high('bar-card', 12), greaterThanOrEqualTo(3));
    });

    test('its three colours stand out from every ground', () {
      for (final part in DayPart.values) {
        final s = Sky.of(part), c = useColours(s);
        for (final colour in [c.into, c.debit, c.card]) {
          expect(contrast(colour, s.ground), greaterThanOrEqualTo(3), reason: '$part $colour');
        }
      }
    });
  });

  group('A new entry', () {
    testWidgets('by the form: with the credit card, the bank stays as it was', (tester) async {
      final app = await open(tester);
      await app.tap('add-money');
      await app.type('amount', '1,250.50');
      await app.type('what-for', 'Running shoes');
      await app.tapText('Credit card');
      await app.tapText('Save');
      expect(await entries(app), ['29 Running shoes 125050 card shopping 870']);
      expect((textOf('available'), textOf('credit-left')), ('₹50,000', '₹88,749.50'));
    });

    testWidgets('nothing is saved while something is missing, and the form says what', (tester) async {
      final app = await open(tester);
      await app.tap('add-money');
      await app.tapText('Save');
      expect(find.text('Write the amount'), findsOneWidget);
      expect(find.text('Choose debit or credit card'), findsOneWidget);
      expect(find.text('Choose what kind it is'), findsOneWidget);
      expect(await entries(app), isEmpty);
      await app.type('amount', '0');
      expect(find.text('Write the amount'), findsOneWidget);
    });

    testWidgets('pressed twice it is saved once', (tester) async {
      final app = await open(tester);
      await sentence(app, '250 for lunch by debit card');
      final save = find.text('Save');
      await tester.tap(save);
      await tester.tap(save, warnIfMissed: false);
      await app.settle();
      expect(await entries(app), hasLength(1));
      expect(find.byKey(const ValueKey('add-money')).hitTestable(), findsOneWidget);
    });

    testWidgets('the category follows the words until one is chosen', (tester) async {
      final app = await open(tester);
      await app.tap('add-money');
      await app.type('amount', '300');
      await app.tapText('Debit');
      await app.type('what-for', 'Petrol');
      await app.tap('category-family');
      await app.type('what-for', 'Petrol for the trip');
      await app.tapText('Save');
      expect(await entries(app), ['29 Petrol for the trip 30000 debit family 870']);
    });

    testWidgets('after midnight it has the date of the bank statement', (tester) async {
      final app = await open(tester, now: tuesday(24, 30));
      await sentence(app, '120 for tea by debit card');
      await app.tapText('Save');
      expect(await entries(app), ['30 Tea 12000 debit food 30']);
    });

    testWidgets('it can be changed, deleted and brought back', (tester) async {
      final app = await open(tester, prepare: (s) => s.save(spent('a', 'Lunch', 250, day: 28)));
      await app.tap('entry-a');
      await app.type('amount', '300');
      await app.tapText('Save');
      expect(textOf('available'), '₹49,700');
      await app.tap('entry-a');
      await app.tapText('Delete');
      expect(textOf('available'), '₹50,000');
      await app.tapText('Undo');
      expect(await entries(app), ['28 Lunch 30000 debit food -']);
    });
  });

  group('A sentence', () {
    testWidgets('is shown for checking, and nothing is saved before', (tester) async {
      final app = await open(tester);
      await sentence(app, '250 for lunch yesterday at 1 pm by credit card');
      expect(find.textContaining('250 for lunch yesterday'), findsOneWidget);
      expect((fieldText('amount'), fieldText('what-for')), ('250', 'Lunch'));
      expect(await entries(app), isEmpty);
      await app.tapText('Save');
      expect(await entries(app), ['28 Lunch 25000 card food 780']);
    });

    testWidgets('that was not meant leaves nothing behind', (tester) async {
      final app = await open(tester);
      await sentence(app, '250 for lunch by credit card');
      await app.tap(find.byTooltip('Close').last);
      expect(await entries(app), isEmpty);
      expect(textOf('credit-left'), '₹90,000');
    });

    testWidgets('without debit or credit is asked about at once', (tester) async {
      final app = await open(tester);
      await sentence(app, '250 for lunch');
      expect(find.text('Choose debit or credit card'), findsOneWidget);
      await app.tapText('Save');
      expect(await entries(app), isEmpty);
      await app.tapText('Debit');
      expect(find.text('Choose debit or credit card'), findsNothing);
      await app.tapText('Save');
      expect(await entries(app), ['29 Lunch 25000 debit food 870']);
    });

    testWidgets('with two amounts lets the owner pick', (tester) async {
      final app = await open(tester);
      await sentence(app, 'spent 200 and 350 on lunch by debit card');
      expect(fieldText('amount'), '');
      await app.tapText('₹350');
      await app.tapText('Save');
      expect(await entries(app), ['29 Lunch 35000 debit food 870']);
    });

    testWidgets('about cash says that it was counted already', (tester) async {
      final app = await open(tester);
      await sentence(app, '40 for tea by cash');
      expect(find.textContaining('counted when you took it'), findsOneWidget);
    });

    testWidgets('about the salary that entered itself is asked about', (tester) async {
      final app = await open(tester, prepare: (s) => s.saveRepeat(salary(day: 29)));
      expect(await entries(app), ['29 Salary income 8500000 debit salary -']);
      await sentence(app, 'salary came 85000');
      await app.tapText('Save');
      await app.tapText('It is the same');
      expect(await entries(app), hasLength(1));
      expect(textOf('available'), '₹1,35,000');
    });

    testWidgets('about the salary that comes on Friday settles that one', (tester) async {
      final app = await open(tester, prepare: (s) => s.saveRepeat(salary()));
      await sentence(app, 'salary came 85000');
      await app.tapText('Save');
      await app.tapText('It is the same');
      app.now = DateTime(2027, 1, 3, 10);
      await tester.pump(const Duration(minutes: 1));
      await app.settle();
      expect(await entries(app), hasLength(1));
    });
  });

  group('Speaking', () {
    testWidgets('shows the words as they come and then what was understood', (tester) async {
      final app = await open(tester, speech: true);
      await app.tap('speak');
      expect(app.speech.listening, isTrue);
      app.speech.hear(const Words('two hundred'));
      await app.settle();
      expect(find.text('two hundred'), findsOneWidget);
      app.speech.hear(const Words('two hundred and fifty for lunch by credit card', done: true));
      await app.settle();
      expect(app.speech.listening, isFalse);
      expect(fieldText('amount'), '250');
      expect(await entries(app), isEmpty);
      await app.tapText('Save');
      expect(await entries(app), ['29 Lunch 25000 card food 870']);
    });

    testWidgets('can be done again when it was misheard', (tester) async {
      final app = await open(tester, speech: true);
      await app.tap('speak');
      app.speech.hear(const Words('fifteen for lunch by debit card', done: true));
      await app.settle();
      await app.tap('say-again');
      expect(app.speech.listening, isTrue);
      app.speech.hear(const Words('fifty for lunch by debit card', done: true));
      await app.settle();
      await app.tapText('Save');
      expect(await entries(app), ['29 Lunch 5000 debit food 870']);
    });

    testWidgets('closing turns the microphone off', (tester) async {
      final app = await open(tester, speech: true);
      await app.tap('speak');
      await app.tap(find.byTooltip('Close').last);
      expect(app.speech.listening, isFalse);
    });

    testWidgets('writing turns the microphone off', (tester) async {
      final app = await open(tester, speech: true);
      await app.tap('speak');
      await app.type('sentence', '50 for tea by debit card');
      expect(app.speech.listening, isFalse);
      await app.tapText('Check it');
      await app.tapText('Save');
      expect(await entries(app), ['29 Tea 5000 debit food 870']);
    });

    for (final (why, words) in [
      (SpeechTrouble.nothingHeard, 'Nothing was heard'),
      (SpeechTrouble.notAllowed, 'may not use the microphone'),
      (SpeechTrouble.other, 'did not work'),
    ]) {
      testWidgets('says when it cannot: ${why.name}', (tester) async {
        final app = await open(tester, speech: true);
        await app.tap('speak');
        app.speech.hear(Trouble(why));
        await app.settle();
        expect(find.textContaining(words), findsOneWidget);
        expect(app.speech.listening, isFalse);
        await app.tap('listen');
        expect(app.speech.listening, isTrue);
      });
    }

    testWidgets('offers to get what the tablet is missing', (tester) async {
      final app = await open(tester, speech: true);
      await app.tap('speak');
      app.speech.hear(const Trouble(SpeechTrouble.noPackage));
      await app.settle();
      await app.tap('get-speech');
      expect(app.speech.fetched, isTrue);
    });

    testWidgets('a device that cannot do it offers only the written line', (tester) async {
      final app = await open(tester);
      await app.tap('speak');
      expect(find.byKey(const ValueKey('listen')), findsNothing);
      expect(find.textContaining('does not listen here'), findsOneWidget);
      expect(find.byKey(const ValueKey('sentence')), findsOneWidget);
    });
  });

  group('What repeats', () {
    testWidgets('salary enters itself once when the day comes, also while the app is open', (tester) async {
      final app = await open(tester, now: DateTime(2026, 12, 31, 23, 59, 30), prepare: (s) => s.saveRepeat(salary()));
      expect(textOf('available'), '₹50,000');
      app.now = DateTime(2027, 1, 1, 0, 0, 30);
      await tester.pump(const Duration(minutes: 1));
      await app.settle();
      expect(await entries(app), ['1 Salary income 8500000 debit salary -']);
      expect(textOf('available'), '₹1,35,000');
      app.now = DateTime(2027, 1, 2, 9);
      await tester.pump(const Duration(minutes: 1));
      await app.settle();
      expect(await entries(app), hasLength(1));
    });

    testWidgets('an EMI is entered through the form, with everything it missed', (tester) async {
      final app = await open(tester);
      await app.tap('add-repeat');
      await app.type('amount', '7500');
      await app.type('what-for', 'Laptop EMI');
      await app.tapText('Debit');
      await app.tapText('Every month');
      await app.tapText('Save');
      expect(await entries(app), ['29 Laptop EMI 750000 debit loans -']);
      final b = await book(app);
      expect(b.next(b.repeats.single, dec29.add(1))!.day, Day.ymd(2027, 1, 29));
      expect(textOf('available'), '₹42,500');
    });

    testWidgets('changing the amount leaves the past as it was', (tester) async {
      final app = await open(tester, prepare: (s) => s.saveRepeat(salary(day: 29)));
      await app.tap('repeat-salary');
      await app.type('amount', '90000');
      await app.tapText('Save');
      expect(await entries(app), ['29 Salary income 8500000 debit salary -']);
      expect((await book(app)).repeats.single.amount, 9000000);
    });

    testWidgets('one can come on another day, and does not come again', (tester) async {
      final app = await open(tester, prepare: (s) => s.saveRepeat(salary()));
      await app.tap('repeat-salary');
      await app.tapText('It came on another day');
      await app.tapText('Save');
      expect(await entries(app), ['29 Salary income 8500000 debit salary 870']);
      final b = await book(app);
      expect(b.next(b.repeats.single, dec29)!.day, Day.ymd(2027, 2, 1));
    });

    testWidgets('one can be left out, and that can be undone', (tester) async {
      final app = await open(tester, prepare: (s) => s.saveRepeat(salary()));
      await app.tap('repeat-salary');
      await app.tapText('Leave this one out');
      var b = await book(app);
      expect(b.next(b.repeats.single, dec29)!.day, Day.ymd(2027, 2, 1));
      await app.tapText('Undo');
      b = await book(app);
      expect(b.next(b.repeats.single, dec29)!.day, Day.ymd(2027, 1, 1));
    });

    testWidgets('ending it asks first and keeps what was entered', (tester) async {
      final app = await open(tester, prepare: (s) => s.saveRepeat(salary(day: 29)));
      await app.tap('repeat-salary');
      await app.tapText('End it');
      await app.tapText('End it, keep its entries');
      expect((await book(app)).repeats, isEmpty);
      expect(await entries(app), hasLength(1));
    });

    testWidgets('a bill that changes waits with the last amount', (tester) async {
      final app = await open(
        tester,
        prepare: (s) => s.saveRepeat(
          Repeat(
            id: 'power',
            title: 'Electricity',
            category: 'bills',
            kind: Kind.spent,
            amount: 90000,
            dayOfMonth: 28,
            month: monthOf(dec29),
            since: Day.ymd(2026, 12, 1),
            varies: true,
          ),
        ),
      );
      expect(await entries(app), isEmpty);
      expect(find.textContaining('Electricity'), findsWidgets);
      await app.tapText('Not this time');
      expect(find.text('Paid'), findsNothing);
      await app.tapText('Undo');
      await app.tapText('Paid');
      expect(fieldText('amount'), '900');
      await app.type('amount', '1120');
      await app.tapText('Save');
      expect(await entries(app), ['28 Electricity 112000 debit bills -']);
      expect(find.text('Bills, Debit'), findsOneWidget, reason: 'it did not enter itself');
      expect(find.text('Paid'), findsNothing);
      expect((await book(app)).repeats.single.amount, 112000);
    });
  });

  group('The card bill', () {
    testWidgets('paying it lowers both, and is not counted as buying', (tester) async {
      final app = await open(tester);
      await app.tap('pay-bill');
      expect(fieldText('amount'), '10,000');
      await app.tapText('Save');
      expect((textOf('available'), textOf('credit-left')), ('₹40,000', '₹1,00,000'));
      expect(find.byKey(const ValueKey('pay-bill')), findsNothing, reason: 'nothing is owed');
    });

    testWidgets('its reminder waits beside those of the activities and follows the amount', (tester) async {
      final app = await open(tester);
      expect(app.reminders.waiting.single.body, contains('₹10,000'));
      await sentence(app, '250 for lunch by credit card');
      await app.tapText('Save');
      expect(app.reminders.waiting.single.body, contains('₹10,250'));
      await app.tap('pay-bill');
      await app.tapText('Save');
      expect(app.reminders.waiting, isEmpty);
    });
  });

  group('Looking for something', () {
    Future<void> some(MoneyStore s) async {
      await s.save(spent('a', 'Lunch', 250));
      await s.save(spent('b', 'Shoes', 4000, category: 'shopping', side: Side.card));
      await s.save(spent('c', 'Lunch with Meera', 900, month: 11));
    }

    testWidgets('by words, in every month, with what it comes to', (tester) async {
      final app = await open(tester, prepare: some);
      expect(find.byKey(const ValueKey('entry-c')), findsNothing);
      await app.type('money-search', 'lunch');
      expect(find.byKey(const ValueKey('entry-a')), findsOneWidget);
      expect(find.byKey(const ValueKey('entry-b')), findsNothing);
      expect(find.byKey(const ValueKey('entry-c')), findsOneWidget);
      expect(find.textContaining('₹1,150'), findsOneWidget);
      await app.tap('clear-search');
      expect(find.byKey(const ValueKey('entry-b')), findsOneWidget);
      expect(fieldText('money-search'), '');
    });

    testWidgets('by card and amount', (tester) async {
      final app = await open(tester, prepare: some);
      await app.tap('money-filter');
      await app.tapText('Credit card');
      await app.type('at-least', '1000');
      await app.tapText('Show');
      expect(find.byKey(const ValueKey('entry-a')), findsNothing);
      expect(find.byKey(const ValueKey('entry-b')), findsOneWidget);
      expect(find.textContaining('2 limits'), findsOneWidget);
    });

    testWidgets('another month, and back', (tester) async {
      final app = await open(tester, prepare: some);
      await app.tap('month-${Day.ymd(2026, 11, 1).number}');
      expect(find.byKey(const ValueKey('entry-c')), findsOneWidget);
      expect(find.byKey(const ValueKey('entry-a')), findsNothing);
      await app.tap('this-month');
      expect(find.byKey(const ValueKey('entry-a')), findsOneWidget);
    });
  });

  for (final (name, size) in [
    ('sideways', squareTablet),
    ('upright', squareTablet.flipped),
    ('zoomed', squareTabletZoomed),
    ('phone', phone),
  ]) {
    testWidgets('a sentence written with the keyboard open is not lost, $name', (tester) async {
      final app = await open(tester, size: size);
      await app.tap('speak');
      await app.tap('sentence');
      await raiseKeyboard(tester, 480);
      await app.type('sentence', '250 for lunch by debit card');
      tester.view.viewInsets = FakeViewPadding.zero;
      await app.settle();
      await app.tapText('Check it');
      expect(fieldText('amount'), '250');
      await app.tapText('Save');
      expect(await entries(app), hasLength(1));
    });
  }

  testWidgets('when saving fails, the form stays open, says so, and works again', (tester) async {
    final app = await open(tester, begun: false);
    Future<void> sql(String words) async => tester.runAsync(() => app.db.customStatement(words));
    await sql("CREATE TRIGGER full BEFORE INSERT ON money_entries BEGIN SELECT RAISE(ABORT, 'full'); END");
    await sql("CREATE TRIGGER full_too BEFORE INSERT ON settings BEGIN SELECT RAISE(ABORT, 'full'); END");
    await sentence(app, '250 for lunch by debit card');
    await app.tapText('Save');
    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect(fieldText('amount'), '250');
    await sql('DROP TRIGGER full');
    await app.tapText('Save');
    expect(await entries(app), hasLength(1));

    await app.tap('set-up-money');
    await app.type('bank-now', '500');
    await app.tapText('Save');
    expect(find.textContaining('could not be saved'), findsOneWidget);
    await sql('DROP TRIGGER full_too');
    await app.tapText('Save');
    expect(textOf('available'), '₹500');
  });

  testWidgets('a category or a bill left out that is not stored says so', (tester) async {
    final app = await open(
      tester,
      prepare: (s) => s.saveRepeat(
        Repeat(
          id: 'power',
          title: 'Electricity',
          category: 'bills',
          kind: Kind.spent,
          amount: 90000,
          dayOfMonth: 28,
          month: monthOf(dec29),
          since: Day.ymd(2026, 12, 1),
          varies: true,
        ),
      ),
    );
    Future<void> sql(String words) async => tester.runAsync(() => app.db.customStatement(words));
    await sql("CREATE TRIGGER full_dues BEFORE INSERT ON money_dues BEGIN SELECT RAISE(ABORT, 'full'); END");
    await app.tapText('Not this time');
    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect(find.text('Paid'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await app.settle();
    expect(find.text(notStored), findsNothing);
    await sql("CREATE TRIGGER full BEFORE INSERT ON settings BEGIN SELECT RAISE(ABORT, 'full'); END");
    await app.tap('add-money');
    await app.tap('change-categories');
    await app.tap('new-category');
    await app.type('category-name', 'Dog');
    await app.tap('save-category');
    expect(find.text(notStored), findsOneWidget);
    expect(fieldText('category-name'), 'Dog');
  });

  testWidgets('categories can be named, added and put away', (tester) async {
    final app = await open(tester, prepare: (s) => s.save(spent('a', 'Lunch', 250)));
    await app.tap('add-money');
    await app.tap('change-categories');
    await app.tap('edit-category-food');
    await app.type('category-name', 'Eating');
    await app.tap('save-category');
    await app.tap('new-category');
    await app.type('category-name', 'Dog');
    await app.tap('save-category');
    await app.tap('edit-category-fuel');
    await app.tapText('Put away');
    await app.tap(find.byTooltip('Close').last);
    expect(find.descendant(of: find.byKey(const ValueKey('category-food')), matching: find.text('Eating')), findsOneWidget);
    expect(find.text('Dog'), findsOneWidget);
    expect(find.byKey(const ValueKey('category-fuel')), findsNothing);
    final all = (await book(app)).categories;
    expect((all.first.name, all.last.name, all.firstWhere((c) => c.id == 'fuel').hidden), ('Eating', 'Dog', true));
    expect(all.where((c) => c.id == otherCategory), hasLength(1));
  });

  testWidgets('the phone has everything on one page', (tester) async {
    final app = await open(tester, size: phone, prepare: (s) => s.save(spent('a', 'Lunch', 250)));
    expect(textOf('available'), '₹49,750');
    await tester.scrollUntilVisible(find.byKey(const ValueKey('entry-a')), 200, scrollable: find.byType(Scrollable).first);
    await app.tap('entry-a');
    expect(fieldText('amount'), '250');
  });
}
