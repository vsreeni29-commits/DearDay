import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../activity/ui/activity_home.dart';
import '../core/day_time.dart';
import '../money/state.dart';
import '../money/ui/money_home.dart';
import '../reflect/ui/reflect_home.dart';
import '../theme/sky.dart';
import '../time/ui/time_home.dart';
import 'settings_page.dart';
import 'state.dart';

class Home extends ConsumerWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), module = ref.watch(moduleProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: sky.part == DayPart.morning ? Brightness.dark : Brightness.light,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: isWide(context)
            ? Row(
                children: [
                  _Rail(sky: sky, wide: MediaQuery.sizeOf(context).width >= 1300),
                  Expanded(
                    child: switch (module) {
                      Module.activity => const ActivityWide(),
                      Module.time => const TimeWide(),
                      Module.reflect => const ReflectWide(),
                      Module.money => const MoneyWide(),
                    },
                  ),
                ],
              )
            : Column(
                children: [
                  // Keeps the clock and battery icons readable while the page scrolls.
                  Container(color: sky.sky, height: MediaQuery.paddingOf(context).top),
                  Expanded(
                    child: switch (module) {
                      Module.activity => const ActivityPhone(),
                      Module.time => const TimePhone(),
                      Module.reflect => const ReflectPhone(),
                      Module.money => const MoneyPhone(),
                    },
                  ),
                  _PhoneTabs(sky: sky),
                ],
              ),
      ),
    );
  }
}

/// Pressing the module that is already open goes back to today.
void _open(WidgetRef ref, Module module) {
  if (ref.read(moduleProvider) != module) return ref.read(moduleProvider.notifier).open(module);
  if (module == Module.money) return ref.read(monthProvider.notifier).show(null);
  ref.read(placeProvider.notifier).today();
}

/// The modules along the bottom of a phone.
class _PhoneTabs extends ConsumerWidget {
  const _PhoneTabs({required this.sky});
  final Sky sky;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.watch(moduleProvider);
    return Container(
      color: sky.deep,
      padding: EdgeInsets.fromLTRB(10, 8, 10, 8 + MediaQuery.paddingOf(context).bottom),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Row(
          children: [
            for (final m in Module.values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: m == open,
                  child: Material(
                    color: m == open ? sky.gold : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                    child: InkWell(
                      key: ValueKey('tab-${m.label}'),
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => _open(ref, m),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 60),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(m.icon, size: 25, color: m == open ? sky.goldInk : Colors.white),
                            const SizedBox(height: 2),
                            Text(
                              m.label,
                              style: anek(16, weight: m == open ? 700 : 550, color: m == open ? sky.goldInk : Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The side navigation. Other modules appear here once they are built.
class _Rail extends ConsumerWidget {
  const _Rail({required this.sky, required this.wide});
  final Sky sky;
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget tab(IconData icon, String label, {bool selected = false, required VoidCallback onTap}) {
      final ink = selected ? sky.goldInk : Colors.white;
      final text = FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: anek(wide ? 19 : 16, weight: selected ? 700 : 550, color: ink),
        ),
      );
      return Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? sky.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            key: ValueKey('rail-$label'),
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Container(
              constraints: BoxConstraints(minHeight: wide ? 56 : 72),
              padding: EdgeInsets.symmetric(horizontal: wide ? 18 : 6, vertical: 8),
              child: wide
                  ? Row(
                      children: [
                        Icon(icon, color: ink, size: 26),
                        const SizedBox(width: 14),
                        Flexible(child: text),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, color: ink, size: 26),
                        const SizedBox(height: 4),
                        text,
                      ],
                    ),
            ),
          ),
        ),
      );
    }

    final open = ref.watch(moduleProvider);
    return Container(
      color: sky.deep,
      width: (wide ? 212 : 104) + MediaQuery.paddingOf(context).left,
      padding: EdgeInsets.fromLTRB(
        10 + MediaQuery.paddingOf(context).left,
        MediaQuery.paddingOf(context).top + 20,
        10,
        MediaQuery.paddingOf(context).bottom + 14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Scrolls when there is little room, such as above the keyboard.
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(wide ? 18 : 0, 6, 0, 18),
                    child: Text(
                      wide ? 'Dear Day' : 'Dear\nDay',
                      textAlign: wide ? TextAlign.left : TextAlign.center,
                      textScaler: TextScaler.noScaling,
                      style: anek(wide ? 27 : 20, weight: 750, width: 115, color: Colors.white, height: 1),
                    ),
                  ),
                  for (final m in Module.values) ...[
                    tab(m.icon, m.label, selected: m == open, onTap: () => _open(ref, m)),
                    const SizedBox(height: 6),
                  ],
                ],
              ),
            ),
          ),
          tab(Icons.settings_rounded, 'Settings', onTap: () => openSettings(context)),
        ],
      ),
    );
  }
}
