import 'package:dear_day/app/controls.dart' show notStored;
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/core/speech.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/repeats.dart';
import 'package:dear_day/money/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
      await app.type('card-limit', '1 lakh');
      await app.type('card-owed', '12000');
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
