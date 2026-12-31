import 'package:flutter/foundation.dart' hide Category;

import '../../core/day_time.dart';
import 'categories.dart';
import 'ledger.dart';
import 'money.dart';

/// What was understood of a sentence. Whatever was not clear is left open, so it can be asked for.
@immutable
class Draft {
  const Draft({
    this.amount,
    this.amounts = const [],
    this.kind = Kind.spent,
    this.side,
    this.cash = false,
    this.category,
    this.title = '',
    required this.day,
    this.minute,
    this.isNow = false,
    this.halfUnsaid = false,
  });
  final int? amount;

  /// The amounts that were heard when it is not clear which one counts.
  final List<int> amounts;
  final Kind kind;
  final Side? side;

  /// Paid with cash, which was counted when it was taken from the bank.
  final bool cash;
  final String? category;
  final String title;
  final Day day;
  final int? minute;

  /// Nothing was said about when, so it is taken to be now.
  final bool isNow;

  /// Neither am nor pm was said.
  final bool halfUnsaid;
}

const _units = {
  'zero': 0, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10, //
  'eleven': 11, 'twelve': 12, 'thirteen': 13, 'fourteen': 14, 'fifteen': 15, 'sixteen': 16, 'seventeen': 17, 'eighteen': 18,
  'nineteen': 19,
};
const _tens = {'twenty': 20, 'thirty': 30, 'forty': 40, 'fourty': 40, 'fifty': 50, 'sixty': 60, 'seventy': 70, 'eighty': 80, 'ninety': 90};
const _times = {
  'k': 1000, 'thousand': 1000, 'thousands': 1000, //
  'lakh': 100000, 'lakhs': 100000, 'lac': 100000, 'lacs': 100000,
  'cr': 10000000, 'crore': 10000000, 'crores': 10000000,
};
const _rupees = {'₹', 'rs', 'rupees', 'rupee', 'inr', 'bucks', '/-'};
const _counted = {
  'kg', 'kgs', 'kilo', 'kilos', 'g', 'gm', 'gms', 'gram', 'grams', 'l', 'ltr', 'litre', 'litres', 'liter', 'liters', 'ml', 'km', 'kms', //
  'piece', 'pieces', 'pcs', 'packet', 'packets', 'percent', 'people', 'persons', 'ticket', 'tickets', 'month', 'months', 'day', 'days',
  'week', 'weeks', 'year', 'years', 'hour', 'hours', 'minutes', 'cup', 'cups', 'plate', 'plates', 'dozen', 'x', 'st', 'nd', 'rd', 'th',
};
const _joins = {'by', 'with', 'using', 'on', 'at', 'via', 'through', 'from', 'in', 'for', 'to', 'and', 'back', 'towards'};
const _amountAfter = {
  'spent', 'spend', 'paid', 'pay', 'gave', 'give', 'cost', 'costs', 'costing', 'got', 'received', 'withdrew', 'withdrawn', //
  'withdrawal', 'credited', 'debited', 'charged', 'worth', 'back', 'out',
};
const _spending = {'spent', 'spend', 'paid', 'pay', 'bought', 'buy', 'purchased', 'gave', 'ordered', 'sent', 'donated'};

/// Words that only hold a sentence together, before and after what it is about.
const _before = {
  'i', "i've", "i'd", 'have', 'had', 'has', 'just', 'also', 'then', 'please', 'add', 'spent', 'spend', 'paid', 'pay', 'bought', 'buy', //
  'purchased', 'got', 'get', 'gave', 'received', 'ordered', 'for', 'on', 'to', 'of', 'the', 'a', 'an', 'my', 'from', 'at', 'by', 'with',
  'using',
  'via',
  'through',
  'in',
  'and',
  'was',
  'is',
  'it',
  'cost',
  'costs',
  'came',
  'credited',
  'debited',
  'charged',
  'refund',
  'refunded',
  'me', 'worth', 'around', 'about', 'expense', 'payment', 'towards', 'toward', 'withdrew', 'only', 'off', 'earned', 'deposited',
};
const _after = {
  'for', 'on', 'to', 'of', 'the', 'a', 'an', 'my', 'from', 'at', 'by', 'with', 'using', 'via', 'through', 'in', 'and', 'was', 'is', 'it', //
  'cost', 'costs', 'costing', 'came', 'credited', 'debited', 'charged', 'paid', 'spent', 'got', 'received', 'around', 'about', 'worth', 'i',
  'have', 'has', 'been', 'done', 'just', 'payment', 'towards', 'toward', 'only', 'refund', 'refunded',
};
const _verbs = {'i', "i've", 'spent', 'paid', 'bought', 'got', 'came', 'credited', 'debited', 'using', 'by', 'via', 'through'};

final _small = '(?:\\d{1,2}|${[..._units.keys, ..._tens.keys].join('|')})';
final _month = '(${[for (final m in monthNames) '$m|${m.substring(0, 3)}'].join('|')}|sept)'.toLowerCase();
const _nth = '(?: (?:st|nd|rd|th))?';
const _notMoney = r'(?! (?:rupees?|rs|bucks|/-|paise|k|thousand|lakhs?|hundred|percent|each|per)\b)';

class _Word {
  _Word(this.text, this.from, this.to);
  final String text;
  final int from, to;
  bool used = false;
}

/// An amount somewhere in the sentence.
class _Number {
  _Number(this.from, this.to, this.paise, {required this.marked});

  /// The words it is made of, [to] not included.
  final int from, to;

  /// Null when it cannot be an amount.
  final int? paise;

  /// Whether "rupees" was said with it.
  final bool marked;
}

class _Reader {
  _Reader(this.sentence) {
    for (final m in RegExp(
      r"₹|[ap]\.m\b\.?|\d+(?:[.,]\d+)*|/-|(?<=\d)[-/:](?=\d)|\p{L}\p{M}*(?:[\p{L}\p{M}]|['’](?=\p{L}))*",
      unicode: true,
      caseSensitive: false,
    ).allMatches(sentence)) {
      var text = m[0]!.toLowerCase().replaceAll('’', "'");
      if (text.startsWith(RegExp(r'[ap]\.m'))) text = '${text[0]}m';
      if (text.endsWith("'s")) text = text.substring(0, text.length - 2);
      if (text == '-') text = '/';
      words.add(_Word(text, m.start, m.end));
    }
  }
  final String sentence;
  final words = <_Word>[];

  /// The words that are still open, one space between them, with "|" for those that were understood.
  (String, List<int>) get _line {
    final line = StringBuffer(), starts = <int>[];
    for (final w in words) {
      if (starts.isNotEmpty) line.write(' ');
      starts.add(line.length);
      line.write(w.used ? '|' : w.text);
    }
    return ('$line', starts);
  }

  bool has(String pattern) => RegExp('(?<![^ ])(?:$pattern)(?![^ ])').hasMatch(_line.$1);

  /// Finds [pattern] and marks its words as understood, if [ok].
  RegExpMatch? take(String pattern, {bool Function(RegExpMatch)? ok}) {
    final (line, starts) = _line;
    for (final m in RegExp('(?<![^ ])(?:$pattern)(?![^ ])').allMatches(line)) {
      if (ok != null && !ok(m)) continue;
      for (final (i, at) in starts.indexed) {
        if (at >= m.start && at < m.end) words[i].used = true;
      }
      return m;
    }
    return null;
  }

  /// A number below 100 in digits or words, and where it ends.
  (int, int)? _below100(int i) {
    if (i >= words.length || words[i].used) return null;
    final tens = _tens[words[i].text];
    if (tens == null) return _units[words[i].text] == null ? null : (_units[words[i].text]!, i + 1);
    final unit = i + 1 < words.length && !words[i + 1].used ? _units[words[i + 1].text] : null;
    return unit != null && unit > 0 && unit < 10 ? (tens + unit, i + 2) : (tens, i + 1);
  }

  /// The number that starts at [i], such as "1,250.50", "2 lakh 50 thousand", "two hundred and fifty" or "two fifty".
  _Number? _numberAt(int i) {
    String? text(int j) => j < words.length && !words[j].used ? words[j].text : null;
    var at = i, total = 0, last = 1 << 40;
    // The part that is still being read, and what it ends with.
    int? open;
    var afterHundred = false, inWords = false, paired = false, clear = true;
    bool large(String? word) => word == 'hundred' || word != 'k' && _times.containsKey(word);
    if (large(text(i)) || (text(i) == 'a' || text(i) == 'an') && large(text(i + 1))) {
      open = 100;
      if (!large(text(i))) at++;
    }
    while (text(at) != null) {
      final word = text(at)!;
      if (word == 'and' && at > i) {
        if (open != null && text(at + 1) == 'a' && text(at + 2) == 'half') {
          open += 50;
          at += 3;
          continue;
        }
        final goesOn = afterHundred || open == null && total > 0;
        final next = _below100(at + 1)?.$1 ?? (RegExp(r'^\d').hasMatch(text(at + 1) ?? '') ? 0 : null);
        if (!goesOn || next == null) break;
        at++;
        // "One lakh and fifty" is clear, "one lakh fifty" may mean one and a half.
        if (_below100(at) case (final n, final end)?) {
          open = (open ?? 0) + n * 100;
          at = end;
          afterHundred = false;
          inWords = true;
          paired = true;
          continue;
        }
      }
      if (word == 'hundred' && open != null && open < 10000) {
        open *= 100;
        afterHundred = true;
        at++;
      } else if (_times[word] case final times? when open != null && times < last) {
        total += open * times;
        last = times;
        open = null;
        afterHundred = inWords = paired = false;
        at++;
      } else if (RegExp(r'^\d').hasMatch(text(at)!)) {
        final value = parseRupees(text(at)!);
        if (open != null && !(afterHundred && value != null && value < 10000)) break;
        if (value == null) return total == 0 && open == null ? _Number(i, at + 1, null, marked: false) : null;
        if (open == null && total > 0 && value >= last * 100) break;
        open = (open ?? 0) + value;
        afterHundred = false;
        at++;
      } else if (_below100(at) case (final n, final end)?) {
        if (open == null) {
          open = n * 100;
          if (last >= 100000 && total > 0 && _times[text(end)] == null && text(end) != 'hundred') clear = false;
        } else if (afterHundred) {
          open += n * 100;
          paired = true;
        } else if (inWords && !paired && n >= 10) {
          open = open * 100 + n * 100;
          paired = true;
        } else {
          break;
        }
        afterHundred = false;
        inWords = true;
        at = end;
      } else {
        break;
      }
    }
    if (at == i || open == null && total == 0) return null;
    final paise = total + (open ?? 0);
    return _Number(i, at, clear && paise > 0 && paise <= mostRupees * 100 ? paise : null, marked: false);
  }

  List<_Number> numbers() {
    final found = <_Number>[];
    for (var i = 0; i < words.length;) {
      final n = words[i].used ? null : _numberAt(i);
      if (n == null) {
        i++;
        continue;
      }
      var from = n.from, to = n.to, paise = n.paise;
      String? text(int j) => j >= 0 && j < words.length && !words[j].used ? words[j].text : null;
      var marked = false;
      if (_rupees.contains(text(to))) {
        marked = true;
        to++;
        if (text(to) == '/-') to++;
      }
      // "Rupees 500", unless the word belongs to the number before it.
      if (_rupees.contains(text(from - 1)) && (found.isEmpty || found.last.to < from)) {
        marked = true;
        from--;
      }
      if (!marked && text(to) == 'paise') {
        marked = true;
        to++;
        if (paise != null) paise = paise % 100 == 0 && paise < 10000 ? paise ~/ 100 : null;
      } else if (marked) {
        final small = _numberAt(text(to) == 'and' ? to + 1 : to);
        if (small != null && text(small.to) == 'paise') {
          final p = small.paise;
          paise = paise == null || p == null || p % 100 != 0 || p >= 10000 || paise % 100 != 0 ? null : paise + p ~/ 100;
          to = small.to + 1;
        }
      }
      found.add(_Number(from, to, paise, marked: marked));
      i = to;
    }
    return found;
  }

  /// The amount, and those that were heard when it is not clear.
  (_Number?, List<int>) amount() {
    String? text(int j) => j >= 0 && j < words.length ? words[j].text : null;
    final all = numbers();
    bool alone(_Number n) => !all.any((o) => o != n && (o.to == n.from || o.from == n.to));
    (_Number?, List<int>) settle(List<_Number> of) =>
        of.length == 1 && of.single.paise != null && alone(of.single) ? (of.single, const []) : (null, [for (final n in of) ?n.paise]);

    bool ends(_Number n) => n.to >= words.length || words[n.to].used || _joins.contains(text(n.to));
    bool few(_Number n) => n.paise != null && n.paise! <= 2000;

    final marked = [
      for (final n in all)
        if (n.marked) n,
    ];
    // "One" is rarely an amount, "5 kg" never is, and "2 coffees" says how many.
    final possible = [
      for (final n in all)
        if (!_counted.contains(text(n.to)) && !(n.to - n.from == 1 && text(n.from) == 'one') && !(few(n) && !ends(n))) n,
    ];
    // "200 and 50" can be one amount or two.
    final only = marked.length == 1 ? marked.single : null;
    for (final a in possible) {
      final b = possible.where((n) => n.from == a.to + 1 && text(a.to) == 'and').firstOrNull;
      if (b == null || possible.length > 2 || (only != null && only != a && only != b)) continue;
      if (a.paise case final x?) {
        if (b.paise case final y?) {
          use(a.from, b.to);
          return (null, [x, y, x + y]);
        }
      }
    }
    if (marked.isNotEmpty) return settle(marked);
    final paid = [
      for (final n in possible)
        if (_amountAfter.contains(text(n.from - 1)) && ends(n)) n,
    ];
    return settle(paid.length == 1 ? paid : possible);
  }

  void use(int from, int to) {
    for (var i = from; i < to; i++) {
      words[i].used = true;
    }
  }

  /// What is left once everything else was understood.
  String title() {
    final parts = <String>[];
    for (var i = 0; i < words.length;) {
      if (words[i].used) {
        i++;
        continue;
      }
      var from = i;
      while (i < words.length && !words[i].used) {
        i++;
      }
      var to = i;
      while (to > from && _after.contains(words[to - 1].text)) {
        to--;
      }
      while (from < to && (parts.isEmpty ? _before : _verbs).contains(words[from].text)) {
        from++;
      }
      if (from < to) parts.add(sentence.substring(words[from].from, words[to - 1].to));
    }
    final text = parts.join(' ').replaceAll(RegExp(r'\s+'), ' ');
    return text.isEmpty ? '' : text[0].toUpperCase() + text.substring(1);
  }
}

int? _number(String? text) => text == null ? null : int.tryParse(text) ?? _units[text] ?? _tens[text];

/// Turns "250 for lunch at 1 pm by credit card" into an entry to check.
///
/// [known] holds the categories that were chosen before, by the lower-case words they were for.
Draft understand(String sentence, {required DateTime now, required List<Category> categories, Map<String, String> known = const {}}) {
  final r = _Reader(sentence), today = Day.of(now), nowMinute = now.hour * 60 + now.minute;

  // Paying the card bill, before "credit card" is taken to be what something was paid with.
  final paysCard = r.take('(?:(?:of|for|towards?|to) )?(?:the |my )?(?:credit )?card (?:bill|dues?|outstanding)(?: payment)?') != null;
  final mayPayCard = r.has('credit card payment|paid (?:off )?(?:the |my )?credit card|(?:towards?|to) (?:the |my )?credit card');
  final cashback = r.has('cashback');

  // Which way it went, when that is said first or with the words for it.
  final fromAtm = r.has('from (?:the |an )?atm');
  final saysOut =
      r.take(fromAtm ? '^(?:money|cash) out' : '^(?:(?:add|enter) )?(?:money|cash) out(?:flow)?|(?:(?:money|cash) )?outflow') != null;
  final saysIn =
      !saysOut &&
      r.take('^(?:(?:add|enter) )?(?:money|cash) in(?! (?:cash|hand))|(?:(?:money|cash) )?inflow|(?:(?:money|cash) )?income(?! tax)') !=
          null;

  // Cash.
  final takesOut =
      fromAtm && saysOut ||
      r.take('withdrew|withdrawn|withdraw|withdrawal') != null ||
      r.has('(?:cash|money|atm).*') && r.take('took out') != null ||
      fromAtm && r.take('took|taken|got') != null;
  final saysCash = r.take('(?:(?:by|in|with|using|as) )?(?:the |my )?(?:hard )?cash(?: withdrawal)?') != null;

  // What it was paid with.
  const how = '(?:(?:by|with|using|on|through|via|from|in|to|towards?) )?(?:the |my |a )?';
  var credit = false, debit = false, other = false;
  while (r.take('${how}credit(?: card)?|${how}cc') != null) {
    credit = true;
  }
  while (r.take('${how}debit(?: card)?') != null) {
    debit = true;
  }
  while (r.take(
        '$how(?:upi|g ?pay|google pay|phone ?pe|phone pay|paytm|bhim|(?:net|internet|mobile) ?banking|neft|imps|rtgs|atm(?: card)?|'
        'bank transfer|bank account|cheque)|by check|(?:from|by|through) (?:the |my )?(?:bank|(?:[a-z]+ )?account)',
      ) !=
      null) {
    other = true;
  }
  if (!credit && r.has('debited')) other = true;
  r.take('(?:by|with|using|on|through|via|from) (?:the |my |a )?(?:[a-z]+ )?card|mastercard');
  r.take(r'(?<=\| )card');
  if (credit && debit) r.take(r'(?<=\| )or(?= \|)');
  final side = takesOut || paysCard
      ? Side.debit
      : credit && debit
      ? null
      : credit
      ? Side.card
      : debit || other
      ? Side.debit
      : null;

  // Which day.
  Day? day;
  String? part;
  var lastNight = false;
  Day? latest(int month, int dayOfMonth, [int? year]) {
    for (final y in year != null ? [year] : [today.year, today.year - 1]) {
      final d = Day.ymd(y, month, dayOfMonth);
      if (d.month == month && d.dayOfMonth == dayOfMonth && (d <= today || year != null)) return d;
    }
    return null;
  }

  int monthNumber(String name) => monthNames.indexWhere((m) => m.toLowerCase().startsWith(name.substring(0, 3))) + 1;
  int? year(String? text) {
    final y = int.tryParse(text ?? '');
    return y == null || y > 99 ? y : 2000 + y;
  }

  bool date(String pattern, Day? Function(RegExpMatch) read) => r.take(pattern, ok: (m) => (day = read(m)) != null) != null;
  final years = '(${today.year}|${today.year - 1})';
  if (r.take('(?:on )?(?:the )?day before yesterday') != null) {
    day = today.add(-2);
  } else if (r.take('last night') != null) {
    (day, part, lastNight) = (today.add(-1), 'night', true);
  } else if (r.take('yesterday(?: (morning|afternoon|evening|night))?') case final m?) {
    (day, part) = (today.add(-1), m[1]);
  } else if (r.take('(?:this|today) (morning|afternoon|evening|night)|today|tonight') case final m?) {
    (day, part) = (today, m[1] ?? (m[0] == 'tonight' ? 'night' : null));
  } else if (r.take('($_small|a|an) (days?|weeks?) ago') case final m?) {
    final n = _number(m[1]) ?? 1;
    day = today.add(-(m[2]!.startsWith('week') ? 7 * n : n));
  } else {
    final weekdays = weekdayNames.join('|').toLowerCase();
    final _ =
        date('(?:on )?(last )?($weekdays)', (m) {
          final back = (today.weekday - 1 - weekdayNames.indexWhere((w) => w.toLowerCase() == m[2])) % 7;
          return today.add(back == 0 && m[1] != null ? -7 : -back);
        }) ||
        date('(?:on )?(?:the )?(\\d{1,2})$_nth(?: of)? $_month(?: $years$_notMoney)?', (m) {
          return latest(monthNumber(m[2]!), int.parse(m[1]!), year(m[3]));
        }) ||
        date('(?:on )?$_month (\\d{1,2})$_nth$_notMoney(?: $years$_notMoney)?', (m) {
          return latest(monthNumber(m[1]!), int.parse(m[2]!), year(m[3]));
        }) ||
        date('(?:on )?(\\d{1,2}) / (\\d{1,2}) / ((?:20)?\\d{2})', (m) => latest(int.parse(m[2]!), int.parse(m[1]!), year(m[3]))) ||
        date('on (\\d{1,2}) / (\\d{1,2})', (m) => latest(int.parse(m[2]!), int.parse(m[1]!))) ||
        date('on (?:the )?(\\d{1,2}) (?:st|nd|rd|th)', (m) {
          final n = int.parse(m[1]!);
          for (var back = 0; back < 3; back++) {
            final first = today.firstOfMonth.monthsLater(-back);
            final d = latest(first.month, n, first.year);
            if (d != null && d <= today) return d;
          }
          return null;
        });
  }

  // What time.
  if (r.take('(?:in the |at )(morning|afternoon|evening|night)') case final m?) part ??= m[1];
  int? minute;
  String? half;
  var exact = false;
  bool time(String pattern, (int?, int?) Function(RegExpMatch) read) {
    bool ok(RegExpMatch m) {
      final (h, min) = read(m);
      final group = m.groupNames.contains('half') ? m.namedGroup('half') : null;
      if (h == null || min == null || h > 23 || min > 59 || min < 0 || (h == 0 || h > 12) && group != null) return false;
      minute = h * 60 + min;
      half = group;
      exact = h == 0 || h > 12;
      return true;
    }

    return r.take('(?:(?:at|around|about) )*(?:$pattern)', ok: ok) != null;
  }

  (int?, int?) split(String text) {
    final p = text.split('.');
    return p.length == 2 && p[1].length == 2 ? (int.tryParse(p[0]), int.tryParse(p[1])) : (null, null);
  }

  const mayHalf = '(?: (?<half>am|pm))?', mustHalf = ' (?<half>am|pm)';
  final clear =
      time('(half past|quarter past|quarter to) ($_small)$mayHalf', (m) {
        final h = _number(m[2]);
        return switch (m[1]) {
          'half past' => (h, 30),
          'quarter past' => (h, 15),
          _ => (h == 1 ? 12 : (h ?? 99) - 1, 45),
        };
      }) ||
      time('(\\d{1,2}) : (\\d{2})$mayHalf', (m) => (int.parse(m[1]!), int.parse(m[2]!))) ||
      time('(\\d{1,2}\\.\\d{2})$mustHalf', (m) => split(m[1]!)) ||
      time('($_small)(?: ($_small)(?: ($_small))?)?$mustHalf', (m) {
        // "one thirty five pm"
        final more = m[3] == null ? 0 : _number(m[3])!;
        return more > 9 ? (null, null) : (_number(m[1]), m[2] == null ? 0 : _number(m[2])! + more);
      }) ||
      time("($_small) o ?'?clock$mayHalf", (m) => (_number(m[1]), 0));
  if (!clear && r.take('(?:at )?(?:noon|midday)') != null) (minute, exact) = (720, true);
  if (minute == null && r.take('at midnight') != null) (minute, exact) = (0, true);

  // "At 1" is a time only when the amount is somewhere else.
  final maybe = RegExp('^(?:$_small)\$');
  final before = [for (final w in r.words) w.used];
  var guessed = false;
  if (minute == null) {
    guessed =
        r.take(
          '(?:at|around|about) (\\d{1,2}\\.\\d{2}|$_small)(?: ($_small))?$_notMoney',
          ok: (m) {
            final (h, min) = m[1]!.contains('.')
                ? split(m[1]!)
                : (maybe.hasMatch(m[1]!) ? _number(m[1]) : null, m[2] == null ? 0 : _number(m[2]));
            if (h == null || min == null || h < 1 || h > 12 || min > 59 || m[2] != null && min < 10) return false;
            minute = h * 60 + min;
            return true;
          },
        ) !=
        null;
  }
  var (amount, amounts) = r.amount();
  if (guessed && amount == null) {
    for (final (i, used) in before.indexed) {
      r.words[i].used = used;
    }
    minute = null;
    (amount, amounts) = (null, const []);
  }

  // What happened.
  final open = {
    for (final w in r.words)
      if (!w.used) w.text,
  };
  String? word(int i) => i >= 0 && i < r.words.length ? r.words[i].text : null;
  // "Ravi gave me 500", but not "the shop gave me 2 shirts for 500".
  final givesMe =
      amount != null && word(amount.from - 1) == 'me' && const {'gave', 'paid', 'sent', 'transferred'}.contains(word(amount.from - 2));
  if (givesMe) r.use(amount.from - 2, amount.from);
  final spends = saysOut || !givesMe && open.any(_spending.contains);
  final refunded = cashback || r.has('refund|refunded|money back');
  final gotBack = !spends && r.has('(?:got|received) (?:.* )?back');
  if (gotBack || r.has('paid back')) r.take('back');
  final gotAmount = amount != null && amount.from > 0 && r.words[amount.from - 1].text == 'got';
  final arrives = open.any(const {'credited', 'received', 'deposited', 'earned', 'came', 'got'}.contains);
  final cameNext = amount != null && word(amount.to) == 'came' && word(amount.to + 1) == 'from';
  final income =
      !spends &&
      (saysIn ||
          givesMe ||
          cameNext ||
          open.contains('sold') ||
          open.any(const {'salary', 'bonus', 'stipend', 'credited', 'received', 'deposited', 'earned'}.contains) ||
          gotAmount ||
          arrives && open.contains('interest'));
  if (amount != null) r.use(amount.from, amount.to);
  var title = r.title();
  final kind = paysCard || mayPayCard && title.isEmpty && !takesOut
      ? Kind.bill
      : refunded || gotBack
      ? Kind.refund
      : income && side != Side.card
      ? Kind.income
      : Kind.spent;
  if (kind == Kind.bill) title = 'Card bill';
  if (takesOut) title = 'Cash';

  // Morning or evening, when only the hour was said.
  final said = minute;
  if (said != null && !exact) {
    final hour = said ~/ 60 % 12, past = said % 60, am = hour * 60 + past, pm = am + 720;
    final words = title.toLowerCase();
    minute = switch ((half, part)) {
      ('am', _) => am,
      ('pm', _) => pm,
      (_, 'morning') => am,
      (_, 'afternoon' || 'evening') => pm,
      (_, 'night') => hour >= 6 ? pm : am,
      _ when words.contains('breakfast') => am,
      _ when words.contains('lunch') => hour == 11 ? am : pm,
      _ when words.contains('dinner') || words.contains('supper') => pm,
      _ when day != null && day != today => hour >= 7 ? am : pm,
      _ when pm <= nowMinute => pm,
      _ when am <= nowMinute && am >= 360 => am,
      _ => day == null && pm > nowMinute && am < 360 ? pm : am,
    };
  }
  final isNow = day == null && part == null && minute == null;
  if (lastNight && minute != null && minute! < 360) day = today;
  // Dinner at 9 pm, told the next morning.
  if (day == null && minute != null && minute! > nowMinute) day = today.add(-1);

  return Draft(
    amount: amount?.paise,
    amounts: amounts,
    kind: kind,
    side: kind == Kind.bill || kind == Kind.income ? Side.debit : side,
    cash: saysCash && !takesOut && side == null,
    category: kind == Kind.bill
        ? billCategory
        : takesOut
        ? cashCategory
        : known[title.toLowerCase()] ?? categoryFor(title, kind, categories),
    title: title,
    day: day ?? today,
    minute: isNow ? nowMinute : minute,
    isNow: isNow,
    halfUnsaid: said != null && !exact && half == null && part == null,
  );
}
