/// One reminder, ready to hand to the device.
class Reminder {
  const Reminder({required this.id, required this.at, required this.title, required this.body});

  /// The same for the same reminder, so unchanged ones need not be sent again.
  final int id;
  final DateTime at;
  final String title, body;
}

/// What the device can do about reminders.
abstract interface class ReminderDevice {
  /// Whether this device can show reminders at all.
  bool get available;
  Future<bool> allowed();

  /// Asks the owner. Returns whether reminders may be shown.
  Future<bool> ask();

  /// Makes the waiting reminders match [wanted], touching only what differs.
  Future<void> sync(List<Reminder> wanted);
}

/// For places without reminders, such as the browser preview.
class NoReminders implements ReminderDevice {
  const NoReminders();
  @override
  bool get available => false;
  @override
  Future<bool> allowed() async => false;
  @override
  Future<bool> ask() async => false;
  @override
  Future<void> sync(List<Reminder> wanted) async {}
}

/// What to cancel and what to add so that [waiting] becomes [wanted].
({List<int> cancel, List<Reminder> add}) reminderChanges(Set<int> waiting, List<Reminder> wanted) {
  final ids = {for (final r in wanted) r.id};
  return (
    cancel: [...waiting.difference(ids)],
    add: [
      for (final r in wanted)
        if (!waiting.contains(r.id)) r,
    ],
  );
}

/// A steady 31-bit number for a reminder's text, so an unchanged reminder keeps its number (FNV-1a).
int reminderId(String text) {
  var h = 0x811c9dc5;
  for (final c in text.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  return h & 0x7fffffff;
}
