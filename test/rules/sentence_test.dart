import 'dart:math';

import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/money/rules/categories.dart';
import 'package:dear_day/money/rules/ledger.dart';
import 'package:dear_day/money/rules/money.dart';
import 'package:dear_day/money/rules/sentence.dart';
import 'package:flutter_test/flutter_test.dart';

/// Thursday afternoon.
final now = DateTime(2026, 12, 31, 16, 12);

/// What was understood in one line. "?" stands for what has to be asked.
String heard(String sentence, [DateTime? at]) {
  final d = understand(sentence, now: at ?? now, categories: standardCategories);
  final today = Day.of(at ?? now), back = today.number - d.day.number;
  return [
    d.amount == null ? '?' : plainRupees(d.amount!),
    if (d.kind != Kind.spent) d.kind.name,
    if (d.kind.hasSide) d.side?.name ?? '?',
    d.category ?? '?',
    d.title.isEmpty ? '?' : d.title,
    if (d.isNow)
      'now'
    else
      '${back == 0 ? 'today' : '-$back'} ${d.minute == null ? 'no time' : clock(d.minute!)}${d.halfUnsaid ? '?' : ''}',
  ].join(', ');
}

void main() {
  void all(String name, Map<String, String> cases, [DateTime? at]) => group(name, () {
    for (final MapEntry(:key, :value) in cases.entries) {
      test(key, () => expect(heard(key, at), value));
    }
  });

  all('What the owner said it should understand', {
    'I spent 250 rupees for lunch at 1 pm using credit card': '250, card, food, Lunch, today 1:00 pm',
    'I spent 250 rupees for lunch at 1 pm using debit card': '250, debit, food, Lunch, today 1:00 pm',
    '250 for lunch at 1 pm by credit card': '250, card, food, Lunch, today 1:00 pm',
  });

  all('As the tablet writes down speech', {
    'I spent ₹250 for lunch at 1 p.m. using credit card': '250, card, food, Lunch, today 1:00 pm',
    'i spent rs 250 for lunch at 1:30 p.m. with my debit card': '250, debit, food, Lunch, today 1:30 pm',
    'I spent Rs. 1,250.50 on groceries using my credit card.': '1250.50, card, groceries, Groceries, now',
    '₹1,25,000 paid for the laptop by credit card': '125000, card, shopping, Laptop, now',
    'spent two hundred and fifty rupees for lunch credit card': '250, card, food, Lunch, now',
    'Spent 80 rupees for tea, debit card': '80, debit, food, Tea, now',
    'paid rupees 500 for petrol through UPI': '500, debit, fuel, Petrol, now',
    'I have paid 1200 rupees electricity bill by Google Pay': '1200, debit, bills, Electricity bill, now',
    'I just bought vegetables for 340 rupees with debit': '340, debit, groceries, Vegetables, now',
    "I've spent 99 rupees on a coffee, credit card": '99, card, food, Coffee, now',
  });

  all('Amounts', {
    'lunch 250/- debit': '250, debit, food, Lunch, now',
    'lunch 250rs debit': '250, debit, food, Lunch, now',
    'lunch Rs.250 debit': '250, debit, food, Lunch, now',
    'shoes 2k credit card': '2000, card, shopping, Shoes, now',
    'shoes 2.5k credit card': '2500, card, shopping, Shoes, now',
    'spent 2 thousand 500 on shoes, credit card': '2500, card, shopping, Shoes, now',
    'spent 1 lakh 20 thousand on a laptop, credit card': '120000, card, shopping, Laptop, now',
    'spent 1.5 lakh on a laptop, credit card': '150000, card, shopping, Laptop, now',
    'spent one and a half lakh on a laptop, credit card': '150000, card, shopping, Laptop, now',
    'spent one lakh twenty five thousand on a laptop, credit card': '125000, card, shopping, Laptop, now',
    'spent fifteen hundred on shoes, credit card': '1500, card, shopping, Shoes, now',
    'spent fifteen rupees on tea, debit': '15, debit, food, Tea, now',
    'spent fifty rupees on tea, debit': '50, debit, food, Tea, now',
    'spent two fifty on lunch, debit': '250, debit, food, Lunch, now',
    'spent twelve fifty on shoes, debit': '1250, debit, shopping, Shoes, now',
    'spent one twenty five on lunch, debit': '125, debit, food, Lunch, now',
    'spent a hundred rupees on tea, debit': '100, debit, food, Tea, now',
    'spent a hundred and twenty rupees on tea, debit': '120, debit, food, Tea, now',
    'spent three thousand four hundred and fifty-six rupees on shoes, debit': '3456, debit, shopping, Shoes, now',
    'spent 250 rupees 50 paise on tea, debit': '250.50, debit, food, Tea, now',
    'spent 250 rupees and 50 paise on tea, debit': '250.50, debit, food, Tea, now',
    'spent fifty bucks on tea, debit': '50, debit, food, Tea, now',
    'spent 12 thousand on rent, debit': '12000, debit, rent, Rent, now',
  });

  all('More than one number', {
    'spent 80 for 2 coffees by debit': '80, debit, food, 2 coffees, now',
    '2 coffees for 80 rupees by debit': '80, debit, food, 2 coffees, now',
    '2 coffees for 80 by debit': '80, debit, food, 2 coffees, now',
    '2 coffees 80 debit': '80, debit, food, 2 coffees, now',
    'got 2 coffees for 80 debit': '80, debit, food, 2 coffees, now',
    'spent 80 on coffee for 2 by debit': '80, debit, food, Coffee for 2, now',
    'one coffee for eighty rupees by debit': '80, debit, food, One coffee, now',
    '5 kg rice 400 debit': '400, debit, groceries, 5 kg rice, now',
    'bought 2 litres milk 120 rupees debit': '120, debit, groceries, 2 litres milk, now',
    'recharge for 3 months 799 rupees upi': '799, debit, bills, Recharge for 3 months, now',
    '3 movie tickets 900 rupees credit card': '900, card, fun, 3 movie tickets, now',
    'paid 500 for the 5k run by debit': '500, debit, ?, 5k run, now',
  });

  all('An amount that is not clear is asked for', {
    'lunch by credit card': '?, card, food, Lunch, now',
    '2 coffees by debit': '?, debit, food, 2 coffees, now',
    '250 for lunch for 2 debit': '?, debit, food, 250 for lunch for 2, now',
    '250 lunch for 2 debit': '?, debit, food, 250 lunch for 2, now',
    'spent 500 rupees for shoes and 200 rupees for socks, debit': '?, debit, shopping, 500 rupees for shoes and 200 rupees for socks, now',
    'tea at 10 debit': '?, debit, food, Tea at 10, now',
    'tea at one thirty debit': '?, debit, food, Tea at one thirty, now',
    'spent 1 250 rupees on shoes, debit': '?, debit, shopping, 1 250 rupees on shoes, now',
    'spent 0 rupees on tea, debit': '?, debit, food, 0 rupees on tea, now',
    'spent 99999999999 on tea, debit': '?, debit, food, 99999999999 on tea, now',
    'spent 25.123 rupees on tea, debit': '?, debit, food, 25.123 rupees on tea, now',
    'spent two lakh fifty on a bike, debit': '?, debit, ?, Two lakh fifty on a bike, now',
  });

  all('Which card', {
    'lunch 250 credit': '250, card, food, Lunch, now',
    'lunch 250 on my credit card': '250, card, food, Lunch, now',
    'lunch 250 via gpay': '250, debit, food, Lunch, now',
    'lunch 250 by PhonePe': '250, debit, food, Lunch, now',
    'lunch 250 paytm': '250, debit, food, Lunch, now',
    'lunch 250 from my bank account': '250, debit, food, Lunch, now',
    'rent 18000 by net banking': '18000, debit, rent, Rent, now',
    'rent 18000 through NEFT': '18000, debit, rent, Rent, now',
    'lunch 250 upi with credit card': '250, card, food, Lunch, now',
  });

  all('Which card is asked for when it is not clear', {
    'spent 250 for lunch': '250, ?, food, Lunch, now',
    'spent 250 for lunch by card': '250, ?, food, Lunch, now',
    'spent 250 for lunch with my visa card': '250, ?, food, Lunch, now',
    'spent 250 for lunch, debit or credit': '250, ?, food, Lunch, now',
    'bought a card holder for 300': '300, ?, ?, Card holder, now',
    'greeting card 50 rupees debit': '50, debit, ?, Greeting card, now',
  });

  all('Times', {
    'lunch 250 at 1 pm debit': '250, debit, food, Lunch, today 1:00 pm',
    'lunch 250 at 1pm debit': '250, debit, food, Lunch, today 1:00 pm',
    'lunch 250 at 1.30 pm debit': '250, debit, food, Lunch, today 1:30 pm',
    'lunch 250 at 13:30 debit': '250, debit, food, Lunch, today 1:30 pm',
    'lunch 250 at one thirty debit': '250, debit, food, Lunch, today 1:30 pm?',
    'lunch 250 at one thirty pm debit': '250, debit, food, Lunch, today 1:30 pm',
    'lunch for 250 rupees at half past one, debit': '250, debit, food, Lunch, today 1:30 pm?',
    'lunch for 250 rupees at quarter past 1 pm, debit': '250, debit, food, Lunch, today 1:15 pm',
    'lunch for 250 rupees at quarter to two, debit': '250, debit, food, Lunch, today 1:45 pm?',
    'lunch for 250 rupees at 1 o clock, debit': '250, debit, food, Lunch, today 1:00 pm?',
    "lunch for 250 rupees at 1 o'clock, debit": '250, debit, food, Lunch, today 1:00 pm?',
    'lunch 250 at noon debit': '250, debit, food, Lunch, today 12:00 pm',
    'breakfast 60 at 8 debit': '60, debit, food, Breakfast, today 8:00 am?',
    'lunch 250 at 1 in the afternoon debit': '250, debit, food, Lunch, today 1:00 pm',
    'breakfast 60 at 8 in the morning debit': '60, debit, food, Breakfast, today 8:00 am',
    'breakfast 60 this morning debit': '60, debit, food, Breakfast, today no time',
    'breakfast 60 this morning at 8 debit': '60, debit, food, Breakfast, today 8:00 am',
    'spent 250 at 12 am on snacks debit': '250, debit, food, Snacks, today 12:00 am',
  });

  all('Days', {
    'spent 250 for lunch today by debit': '250, debit, food, Lunch, today no time',
    'spent 250 for lunch yesterday by debit': '250, debit, food, Lunch, -1 no time',
    'yesterday I spent 250 for lunch at 1 pm by debit': '250, debit, food, Lunch, -1 1:00 pm',
    'spent 250 for lunch the day before yesterday by debit': '250, debit, food, Lunch, -2 no time',
    'spent 250 for lunch 3 days ago by debit': '250, debit, food, Lunch, -3 no time',
    'spent 250 for lunch two days ago by debit': '250, debit, food, Lunch, -2 no time',
    'spent 250 for lunch a week ago by debit': '250, debit, food, Lunch, -7 no time',
    'spent 250 for lunch on Monday by debit': '250, debit, food, Lunch, -3 no time',
    'spent 250 for lunch last Friday by debit': '250, debit, food, Lunch, -6 no time',
    'spent 250 for lunch on Thursday by debit': '250, debit, food, Lunch, today no time',
    'spent 250 for lunch last Thursday by debit': '250, debit, food, Lunch, -7 no time',
    'spent 250 for lunch on 3 December by debit': '250, debit, food, Lunch, -28 no time',
    'spent 250 for lunch on 3rd December by debit': '250, debit, food, Lunch, -28 no time',
    'spent 250 for lunch on December 3 by debit': '250, debit, food, Lunch, -28 no time',
    'spent 250 for lunch on Dec 3rd by debit': '250, debit, food, Lunch, -28 no time',
    'spent 250 for lunch on the 3rd of December by debit': '250, debit, food, Lunch, -28 no time',
    'spent 250 for lunch on the 3rd by debit': '250, debit, food, Lunch, -28 no time',
    'spent 250 for lunch on 3/12 by debit': '250, debit, food, Lunch, -28 no time',
    'spent 250 for lunch on 3-12-2026 by debit': '250, debit, food, Lunch, -28 no time',
    'spent 250 for lunch on 3 December 2025 by debit': '250, debit, food, Lunch, -393 no time',
    'spent 250 for lunch on 30 November at 2 pm by debit': '250, debit, food, Lunch, -31 2:00 pm',
    "yesterday's dinner 600 credit card": '600, card, food, Dinner, -1 no time',
    'dinner 600 last night credit card': '600, card, food, Dinner, -1 no time',
    'dinner 600 last night at 9 credit card': '600, card, food, Dinner, -1 9:00 pm',
    'snacks 600 last night at 1 credit card': '600, card, food, Snacks, today 1:00 am',
    'dinner 600 yesterday evening credit card': '600, card, food, Dinner, -1 no time',
    'dinner 600 yesterday at 8 in the evening credit card': '600, card, food, Dinner, -1 8:00 pm',
    'dinner 600 yesterday at 8 credit card': '600, card, food, Dinner, -1 8:00 pm?',
    'dinner 600 at 9 pm credit card': '600, card, food, Dinner, -1 9:00 pm',
    'spent 250 for lunch on 32 December by debit': '250, debit, food, Lunch on 32 December, now',
  });

  all('Just after midnight', {
    'dinner 600 at 9 pm credit card': '600, card, food, Dinner, -1 9:00 pm',
    'taxi 300 at 12:10 am debit': '300, debit, travel, Taxi, today 12:10 am',
    'dinner 600 today credit card': '600, card, food, Dinner, today no time',
  }, DateTime(2027, 1, 1, 0, 30));

  all('Money that comes in', {
    'salary of 85000 came today': '85000, income, salary, Salary, today no time',
    'Salary credited 85,000 rupees': '85000, income, salary, Salary, now',
    'received 5000 rupees from Ravi': '5000, income, ?, Ravi, now',
    'got 5000 from mom': '5000, income, ?, Mom, now',
    'I got my salary of 85000 rupees': '85000, income, salary, Salary, now',
    'interest of 320 rupees credited yesterday': '320, income, interest, Interest, -1 no time',
    'paid salary to the maid 4000 rupees by upi': '4000, debit, rent, Salary to the maid, now',
    'got groceries for 500 by debit': '500, debit, groceries, Groceries, now',
    'money in 5000 from freelancing': '5000, income, work, Freelancing, now',
    'Cash in, 500 from Ravi': '500, income, ?, Ravi, now',
    'cash inflow 2000 from business yesterday': '2000, income, work, Business, -1 no time',
    'Money in, 2500, dividend': '2500, income, interest, Dividend, now',
    'income of 2000 from freelance work': '2000, income, work, Freelance work, now',
    'rental income 12000': '12000, income, rental, Rental, now',
    'income 2000': '2000, income, ?, ?, now',
    'earned 3000 from tuition': '3000, income, work, Tuition, now',
    'commission of 4500 received': '4500, income, work, Commission, now',
    'received 12000 rent from tenant': '12000, income, rental, Rent from tenant, now',
    'sold old phone for 5000': '5000, income, sold, Sold old phone, now',
    'I sold my cycle for 3000 rupees yesterday': '3000, income, sold, Sold my cycle, -1 no time',
    '5000 rupees came from my brother': '5000, income, ?, Brother, now',
    'client paid me 15000': '15000, income, work, Client, now',
    'Ravi gave me 500 rupees': '500, income, ?, Ravi, now',
    'got 500 gift from uncle': '500, income, gift, Gift from uncle, now',
    'bonus 10000': '10000, income, salary, Bonus, now',
  });

  all('What only sounds as if it came in', {
    'paid income tax 5000 by debit': '5000, debit, bills, Income tax, now',
    'income tax 5000 by upi': '5000, debit, bills, Income tax, now',
    'petrol money in cash 300': '300, ?, fuel, Petrol money, now',
    'the shop gave me 2 shirts for 500 by debit card': '500, debit, shopping, Shop gave me 2 shirts, now',
    'bought a phone sold by Ravi for 5000 by debit': '5000, debit, shopping, Phone sold by Ravi, now',
    'spent 200 in cash for tea': '200, ?, food, Tea, now',
    'sold out show tickets, paid 800 by credit card': '800, card, ?, Sold out show tickets, now',
  });

  all('Money that is said to go out', {
    'money out 300 for petrol by debit card': '300, debit, fuel, Petrol, now',
    'Cash out, 300 for petrol by debit card': '300, debit, fuel, Petrol, now',
    'cash outflow 300 petrol credit card': '300, card, fuel, Petrol, now',
    'cash out 2000 from the ATM': '2000, debit, cash, Cash, now',
  });

  all('Money that comes back', {
    'refund of 799 for shoes on credit card': '799, refund, card, shopping, Shoes, now',
    'got back 200 rupees from Swiggy on credit card': '200, refund, card, food, Swiggy, now',
    'cashback 50 rupees credit card': '50, refund, card, ?, Cashback, now',
    'got 300 back for the shoes, debit': '300, refund, debit, shopping, Shoes, now',
    'paid back 500 to Ravi by upi': '500, debit, ?, Ravi, now',
  });

  all('The card bill', {
    'paid the credit card bill 12500': '12500, bill, bill, Card bill, now',
    'I paid my credit card bill of 12,500 rupees yesterday by net banking': '12500, bill, bill, Card bill, -1 no time',
    'paid credit card bill': '?, bill, bill, Card bill, now',
    'credit card payment 5000 rupees': '5000, bill, bill, Card bill, now',
    'paid the card bill of 5000': '5000, bill, bill, Card bill, now',
    'paid my credit card 5000': '5000, bill, bill, Card bill, now',
    'paid 5000 towards credit card': '5000, bill, bill, Card bill, now',
    'paid the phone bill 499 by credit card': '499, card, bills, Phone bill, now',
  });

  all('Cash', {
    'withdrew 5000 from the ATM': '5000, debit, cash, Cash, now',
    'took out 2000 rupees cash yesterday': '2000, debit, cash, Cash, -1 no time',
    'cash withdrawal 3000': '3000, debit, cash, Cash, now',
  });
  test('Paid with cash is noticed, because cash was counted when it was taken out', () {
    for (final s in ['spent 40 rupees on tea by cash', 'tea 40 cash', 'paid 40 in cash for tea']) {
      final d = understand(s, now: now, categories: standardCategories);
      expect((d.cash, d.side, d.title, d.amount), (true, null, 'Tea', 4000), reason: s);
    }
    expect(understand('withdrew 5000 cash', now: now, categories: standardCategories).cash, false);
  });

  all('What it was for', {
    'spent 450 on an uber to the airport by debit': '450, debit, travel, Uber to the airport, now',
    'paid 500 to Ravi for the movie tickets yesterday by upi': '500, debit, fun, Ravi for the movie tickets, -1 no time',
    '250 for lunch at 1 pm with friends by credit card': '250, card, food, Lunch with friends, today 1:00 pm',
    'bought vegetables and fruits at the market for 300 with debit card': '300, debit, groceries, Vegetables and fruits at the market, now',
    'home loan EMI 15000 debit': '15000, debit, loans, Home loan EMI, now',
    'medicines for dad 640 rupees credit card': '640, card, health, Medicines for dad, now',
    'school fees 12000 rupees debit': '12000, debit, education, School fees, now',
    'Netflix 649 credit card': '649, card, fun, Netflix, now',
    'dinner at Taj Mahal hotel 3200 rupees credit card': '3200, card, food, Dinner at Taj Mahal hotel, now',
    'spent 250 rupees by debit card': '250, debit, ?, ?, now',
    'auto 60 rupees upi': '60, debit, travel, Auto, now',
    'gift for Asha 1500 credit card': '1500, card, ?, Gift for Asha, now',
    '': '?, ?, ?, ?, now',
    'hello': '?, ?, ?, Hello, now',
    '...': '?, ?, ?, ?, now',
  });

  all('Indian English', {
    'Today morning I bought milk for 60 rupees with UPI': '60, debit, groceries, Milk, today no time',
    'sent 3000 rupees to dad through Google Pay yesterday night': '3000, debit, family, Sent to dad, -1 no time',
    'EMI 12,500 debited today': '12500, debit, loans, EMI, today no time',
    'Debited 500 rupees for Netflix': '500, debit, fun, Netflix, now',
    'My salary has been credited 85,000 rupees': '85000, income, salary, Salary, now',
    'took 500 rupees from ATM': '500, debit, cash, Cash, now',
    'paid hundred rupees for parking debit card': '100, debit, travel, Parking, now',
    'paid 1 hundred rupees for parking debit card': '100, debit, travel, Parking, now',
    'paid 350 rupees for haircut from my SBI account': '350, debit, health, Haircut, now',
    'rent 18000 by check': '18000, debit, rent, Rent, now',
    'mobile recharge of rupees 299 done through PhonePe': '299, debit, bills, Mobile recharge, now',
    'credit card annual fee 500': '500, card, ?, Annual fee, now',
    'bought gold for 1 lakh 5 thousand 300 rupees debit': '105300, debit, ?, Gold, now',
    'tip 20 rupees and lunch 200 rupees debit': '?, debit, food, Tip 20 rupees and lunch 200 rupees, now',
  });

  test('A category that was chosen before for the same words is used again', () {
    final d = understand('gift for Asha 1500 credit card', now: now, categories: standardCategories, known: {'gift for asha': 'family'});
    expect(d.category, 'family');
  });
  test("The owner's own category is found by its name", () {
    const own = [...standardCategories, Category('own1', '🎁', 'Gifts')];
    expect(understand('gift for Asha 1500 credit card', now: now, categories: own).category, 'own1');
    expect(understand('gifts 1500 credit card', now: now, categories: own).category, 'own1');
  });
  test('Two amounts are both shown, so the owner can choose', () {
    final d = understand('spent 500 rupees for shoes and 200 rupees for socks', now: now, categories: standardCategories);
    expect(d.amounts, [50000, 20000]);
  });
  test('"200 and 50" may be one amount or two, so all of them are shown', () {
    for (final (words, amounts) in [
      ('spent 200 and 50 on lunch by debit card', [20000, 5000, 25000]),
      ('spent 200 and 350 on lunch by debit card', [20000, 35000, 55000]),
      ('paid 200 and 50 rupees for lunch by debit card', [20000, 5000, 25000]),
      ('200 rupees and 350 for lunch by debit card', [20000, 35000, 55000]),
    ]) {
      final d = understand(words, now: now, categories: standardCategories);
      expect((d.amount, d.title, d.side), (null, 'Lunch', Side.debit), reason: words);
      expect(d.amounts, amounts, reason: words);
    }
  });
  test('An EMI is an EMI, whatever it pays for', () {
    for (final words in ['laptop emi 7500 by debit', 'phone EMI 2000 by credit card', '9000 for the car loan by debit card']) {
      expect(
        understand(words, now: now, categories: standardCategories).category,
        'loans',
        reason: words,
      );
    }
  });

  test('5,000 incomes put together at random are never taken for spending', () {
    final random = Random(5);
    T pick<T>(List<T> of) => of[random.nextInt(of.length)];
    for (var i = 0; i < 5000; i++) {
      final rupee = pick([random.nextInt(99) + 1, random.nextInt(9999) + 1, random.nextInt(300000) + 1]);
      final amount = pick(['$rupee rupees', '₹$rupee', rupees(rupee * 100), 'Rs. $rupee', '${inWords(rupee)} rupees']);
      final (what, category) = pick([('freelance work', 'work'), ('rent', 'rental'), ('salary', 'salary'), ('interest', 'interest')]);
      final (day, back) = pick([('', 0), ('yesterday', 1), ('3 days ago', 3), ('on 20 December', 11)]);
      final sentence = pick([
        'money in $amount from $what $day',
        'cash in $amount $what $day',
        '$day I received $amount from $what',
        '$what of $amount credited $day',
        'income of $amount from $what $day',
        '$what $amount received $day',
        'earned $amount from $what $day',
      ]).replaceAll(RegExp(r'\s+'), ' ').trim();
      final d = understand(sentence, now: now, categories: standardCategories);
      expect((d.kind, d.side, d.category), (Kind.income, Side.debit, category), reason: sentence);
      if (d.amount != null) expect(d.amount, rupee * 100, reason: sentence);
      expect(d.title.toLowerCase(), what, reason: sentence);
      expect(Day.of(now).number - d.day.number, back, reason: sentence);
    }
  });

  test('20,000 sentences put together at random are understood, or asked about, but never misread', () {
    final random = Random(3);
    T pick<T>(List<T> of) => of[random.nextInt(of.length)];
    var asked = 0;
    for (var i = 0; i < 20000; i++) {
      final rupee = pick([random.nextInt(99) + 1, random.nextInt(9999) + 1, random.nextInt(300000) + 1]);
      final amount = pick([
        '$rupee rupees',
        '₹$rupee',
        rupees(rupee * 100),
        'Rs $rupee',
        'Rs. $rupee',
        '$rupee',
        '${inWords(rupee)} rupees',
        inWords(rupee),
      ]);
      final (what, category) = pick([('lunch', 'food'), ('petrol', 'fuel'), ('2 shirts', 'shopping'), ('the electricity bill', 'bills')]);
      final (side, card) = pick([('credit card', Side.card), ('debit card', Side.debit), ('UPI', Side.debit)]);
      final how = '${pick(['by', 'using', 'with my', 'through', 'on'])} $side';
      final hour = random.nextInt(24), minute = pick([0, 15, 30, 45, random.nextInt(60)]), m = minute.toString().padLeft(2, '0');
      final h12 = (hour + 11) % 12 + 1, half = hour < 12 ? 'am' : 'pm';
      final (time, said) = pick([
        ('', null),
        ('at $h12:$m $half', hour * 60 + minute),
        ('at $h12:$m ${half[0]}.m.', hour * 60 + minute),
        ('at $h12 $half', hour * 60),
      ]);
      final (day, back) = pick([('', null), ('yesterday', 1), ('3 days ago', 3), ('on 20 December', 11), ('on Monday', 3)]);
      final sentence = pick([
        'I spent $amount for $what $time $day $how',
        'I spent $amount on $what $day $time $how',
        '$day I paid $amount for $what $time $how',
        'bought $what for $amount $how $day $time',
        '$what $amount $how $time $day',
        'paid $amount $how for $what $day $time',
        '$how $what $amount $day $time',
      ]).replaceAll(RegExp(r'\s+'), ' ').trim();
      final d = understand(sentence, now: now, categories: standardCategories);
      if (d.amount == null) asked++;
      if (d.amount != null) expect(d.amount, rupee * 100, reason: sentence);
      expect(d.side, card, reason: sentence);
      expect(d.kind, Kind.spent, reason: sentence);
      expect(d.category, category, reason: sentence);
      if (d.amount != null) expect(d.title.toLowerCase(), what.replaceFirst('the ', ''), reason: sentence);
      if (said != null) expect(d.minute, said, reason: sentence);
      final late = said != null && said > 16 * 60 + 12;
      expect(Day.of(now).number - d.day.number, back ?? (late ? 1 : 0), reason: sentence);
    }
    expect(asked, lessThan(3500), reason: 'it should not ask all the time');
  });
}

/// 1250 as "one thousand two hundred and fifty".
String inWords(int n) {
  const small = [
    '', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten', 'eleven', 'twelve', //
    'thirteen', 'fourteen', 'fifteen', 'sixteen', 'seventeen', 'eighteen', 'nineteen',
  ];
  const tens = ['', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety'];
  if (n < 20) return small[n];
  if (n < 100) return '${tens[n ~/ 10]} ${small[n % 10]}'.trim();
  for (final (size, word) in [(100000, 'lakh'), (1000, 'thousand'), (100, 'hundred')]) {
    if (n < size) continue;
    final rest = n % size;
    return '${inWords(n ~/ size)} $word${rest == 0 ? '' : ' ${rest < 100 ? 'and ' : ''}${inWords(rest)}'}';
  }
  return '';
}
