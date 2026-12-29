import '../../core/day_time.dart';
import 'model.dart';

class Reminder {
  const Reminder({required this.id, required this.at, required this.title, required this.body});

  /// The same for the same reminder, so unchanged ones need not be sent again.
  final int id;
  final DateTime at;
  final String title, body;
}

/// Some phones refuse more than 500 waiting alarms for one app.
const reminderLimit = 400;

/// How far ahead reminders are handed to the device.
const reminderDays = 30;

/// The reminders to hand to the device, soonest first. When more are waiting
/// beyond [limit], or beyond [windowEnd], the last one asks the owner to open
/// the app, which adds the rest. Otherwise reminders would stop without a word.
List<Reminder> planReminders(List<Occurrence> all, DateTime now, {int limit = reminderLimit, DateTime? windowEnd}) {
  final result = <Reminder>[];
  var goesOn = false;
  for (final o in all) {
    final lead = o.details.lead;
    if (lead == null || o.mark != Mark.open) continue;
    final at = o.anchor.at(o.details.start - lead);
    if (!at.isAfter(now)) continue;
    final title = '${o.details.emoji} ${o.details.name}'.trim();
    final when = lead == 0 ? 'Starts now' : 'Starts at ${clock(o.details.start)}';
    final body = [when, if (o.details.note.isNotEmpty) o.details.note].join('. ');
    if (o.repeats && windowEnd != null && windowEnd.difference(at).inDays < 7) goesOn = true;
    result.add(Reminder(id: _id('${o.key}|$at|$title|$body'), at: at, title: title, body: body));
  }
  result.sort((a, b) => a.at.compareTo(b.at));
  if (result.length <= limit - 1 && !goesOn) return result;
  final kept = result.take(limit - 1).toList();
  final at = kept.last.at;
  return [
    ...kept,
    Reminder(
      id: _id('refresh|$at'),
      at: at,
      title: '🌅 Open Dear Day to keep your reminders',
      body: 'Your next reminders are set up when you open the app.',
    ),
  ];
}

/// A steady 31-bit number for a piece of text (FNV-1a).
int _id(String text) {
  var h = 0x811c9dc5;
  for (final c in text.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  return h & 0x7fffffff;
}
