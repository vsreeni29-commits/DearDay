import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/state.dart';
import '../../core/day_time.dart';
import '../rules/day.dart';
import '../rules/picture.dart';
import '../rules/when.dart';
import '../state.dart';

/// What is being put together: for which time, and from which picture. It lives as long as its page is open.
class Plate extends ChangeNotifier {
  Plate({required this.day, required this.minute, required this.part});
  final Day day;
  int minute;

  /// The part of the day whose habits come first.
  final DayPart part;

  /// The opened picture these foods are on. It is kept with the first food that is added.
  Pixels? picture;
  String? photo;

  /// What was added to the day from here, in its order.
  final added = <Entry>[];

  void add(Entry entry) {
    added.add(entry);
    minute = entry.minute;
    notifyListeners();
  }

  void takeBack(Entry entry) {
    added.removeWhere((e) => e.id == entry.id);
    if (added.isEmpty) photo = null;
    notifyListeners();
  }
}

/// A plate for [part] of the shown day, or for now.
Plate plateFor(WidgetRef ref, {DayPart? part}) {
  final day = ref.read(shownDay), parts = ref.read(partsProvider), now = ref.read(nowSource)();
  final minute = day == ref.read(todayProvider) ? minuteOn(day, now) : null;
  final where = part ?? (minute == null ? parts.partAt(now.hour * 60 + now.minute) : parts.partAt(minute));
  return Plate(
    day: day,
    part: where,
    minute: minuteFor(where, parts, ref.read(shownFood)?.entries ?? const [], now: minute),
  );
}
