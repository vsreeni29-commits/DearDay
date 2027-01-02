import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../activity/rules/reminders.dart';
import '../goals/rules/link.dart';
import '../goals/state.dart';
import '../money/rules/repeats.dart';
import '../money/state.dart';
import '../theme/sky.dart';
import 'home.dart';
import 'pen.dart';
import 'state.dart';

/// Keeps the device's reminders in step with what is planned. It runs when the
/// app opens, comes back on screen, or something changes. Never in the background.
final reminderSync = Provider<void>((ref) {
  final device = ref.watch(platformProvider).reminders;
  if (!device.available) return;
  final life = AppLifecycleListener(onShow: ref.invalidateSelf);
  ref.onDispose(life.dispose);
  final first = ref.watch(todayProvider).add(-1), last = first.add(reminderDays);
  void sync() {
    final schedule = ref.read(scheduleProvider((first, last))).value, book = ref.read(bookProvider);
    final goals = ref.read(goalBookProvider);
    if (schedule == null || (book.isLoading && !book.hasValue) || (goals.isLoading && !goals.hasValue)) return;
    final now = ref.read(nowSource)(), money = book.value;
    device
        .sync([
          ...planReminders(schedule.between(first, last), now, windowEnd: last.add(1).date),
          if (money != null) ?billReminder(money.accounts, money.entries, now),
          if (ref.read(goalPlanProvider) case final plan? when goals.value?.reminds ?? false) ?goalReminder(plan, now),
        ])
        .catchError((Object e) => debugPrint('Reminders could not be updated: $e'));
  }

  ref.listen(scheduleProvider((first, last)), (_, _) => sync());
  ref.listen(bookProvider, (_, _) => sync());
  ref.listen(goalBookProvider, (_, _) => sync());
  sync();
});

/// Weeks start on Monday in the date picker too.
class _MondayFirst extends DefaultMaterialLocalizations {
  const _MondayFirst();
  @override
  int get firstDayOfWeekIndex => 1;
}

class _WordsDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const _WordsDelegate();
  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<MaterialLocalizations> load(Locale locale) => SynchronousFuture(const _MondayFirst());
  @override
  bool shouldReload(_WordsDelegate old) => false;
}

/// Lets a mouse and a stylus drag lists too, as on a touch screen.
class _AnyPointer extends MaterialScrollBehavior {
  const _AnyPointer();
  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

class DearDayApp extends StatelessWidget {
  const DearDayApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Dear Day',
    debugShowCheckedModeBanner: false,
    scrollBehavior: const _AnyPointer(),
    localizationsDelegates: const [_WordsDelegate()],
    builder: (context, child) => _Dressed(child: PenWriting(child: child!)),
    home: const Home(),
  );
}

/// Dresses the whole app in the sky that belongs to what is on screen.
class _Dressed extends ConsumerWidget {
  const _Dressed({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(reminderSync);
    ref.watch(moneyKeeper);
    ref.watch(goalKeeper);
    final part = isWide(context) ? ref.watch(currentPart) : ref.watch(shownPart);
    if (!ref.watch(settingsProvider).hasValue) return ColoredBox(color: Sky.of(part).sky);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
      child: Theme(
        data: _withMessages(skyThemes[part]!, context),
        child: SkyScope(sky: Sky.of(part), child: child),
      ),
    );
  }

  /// A message stands above the row at the bottom, which holds the tabs of a phone, or the views and days of a tablet.
  /// This belongs to the look and not to the message, because the tablet may be turned while the message shows.
  /// Its width also fits into a window that is open, where the message shows too.
  static ThemeData _withMessages(ThemeData look, BuildContext context) => look.copyWith(
    snackBarTheme: look.snackBarTheme.copyWith(
      width: isWide(context) ? 540 : null,
      insetPadding: EdgeInsets.fromLTRB(15, 5, 15, 64 + MediaQuery.textScalerOf(context).scale(24)),
    ),
  );
}
