import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/reflect/rules/span.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parts = DayParts.standard;

  test('the last hour ends now', () {
    expect(Span.last(60, now: 877), const Span(817, 877));
    expect(Span.last(60, now: 877).label, '1:37 to 2:37 pm');
  });

  test('just after the morning starts it may begin before it', () {
    final s = Span.last(120, now: 330);
    expect(s, const Span(210, 330));
    expect(s.label, '3:30 to 5:30 am');
    expect(s.partIn(parts), DayPart.morning, reason: 'It was early this morning, not tonight.');
  });

  test('a day that starts at midnight', () {
    expect(Span.last(60, now: 30).label, '11:30 pm to 12:30 am');
  });

  test('parts of the day', () {
    expect(Span.part(DayPart.afternoon, parts), const Span(720, 1020));
    expect(Span.part(DayPart.night, parts), const Span(1260, 1740));
    expect(Span.part(DayPart.night, parts).partIn(parts), DayPart.night);
    expect(partsBegun(parts, 877), [DayPart.morning, DayPart.afternoon]);
    expect(partsBegun(parts, 1500), DayPart.values);
    expect(partsBegun(parts, null), DayPart.values, reason: 'An earlier day is over.');
  });

  group('An own start and end', () {
    Span between(int a, int b, {int? now}) => Span.between(a, b, parts: parts, now: now);
    test('on the same day', () => expect(between(840, 960), const Span(840, 960)));
    test('past midnight', () => expect(between(1380, 60), const Span(1380, 1500)));
    test('all after midnight still belongs to this day', () => expect(between(60, 120), const Span(1500, 1560)));
    test('an end before the start is on the next morning', () => expect(between(1320, 420), const Span(1320, 1860)));
    test('early this morning, asked later today', () => expect(between(210, 330, now: 840), const Span(210, 330)));
    test('early this morning, asked just after midnight', () => expect(between(30, 60, now: 1510), const Span(1470, 1500)));
    test('later today is allowed', () => expect(between(900, 960, now: 840), const Span(900, 960)));
    test('the same time twice is a whole day', () => expect(between(600, 600), const Span(600, 2040)));
  });
}
