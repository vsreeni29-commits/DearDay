import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/backup_nudge.dart';
import '../../app/controls.dart';
import '../../app/frame.dart';
import '../../app/press.dart';
import '../../app/settings_page.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/scene.dart';
import '../../theme/sky.dart';
import '../rules/ledger.dart' show Way;
import '../state.dart';
import '../store.dart';
import 'entries_pane.dart';
import 'money_form.dart';
import 'say_panel.dart';
import 'summary.dart';

Titles _titles(WidgetRef ref) {
  final month = ref.watch(shownMonth);
  return (title: month.monthName, below: '${month.year}');
}

Future<void> _pickMonth(BuildContext context, WidgetRef ref) async {
  final month = ref.read(monthProvider.notifier), d = await pickDay(context, ref.read(shownMonth));
  if (d != null) month.show(d);
}

/// Speaking where the device can do it by itself, writing a line everywhere else.
class _Buttons extends ConsumerWidget {
  const _Buttons({required this.sky, required this.onSky});
  final Sky sky;
  final bool onSky;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speaks = ref.watch(platformProvider).speech.available;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.end,
      children: [
        PillButton(
          key: const ValueKey('speak'),
          label: speaks ? 'Speak' : 'Write',
          icon: speaks ? Icons.mic_rounded : Icons.edit_rounded,
          onTap: () => speak(context),
          fill: onSky ? sky.gold : sky.action,
          ink: onSky ? sky.goldInk : sky.actionInk,
        ),
        for (final (key, way, icon) in const [('add-money-in', Way.into, Icons.add_rounded), ('add-money', Way.out, Icons.remove_rounded)])
          PillButton(
            key: ValueKey(key),
            label: way.label,
            icon: icon,
            onTap: () => openPanel<void>(context, MoneyForm.add(way: way)),
            fill: onSky ? sky.deep : sky.ground,
            ink: onSky ? Colors.white : sky.ink,
          ),
      ],
    );
  }
}

/// The way back to the month of today.
class _ThisMonth extends ConsumerWidget {
  const _ThisMonth({required this.sky});
  final Sky sky;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(monthProvider) == null
      ? const SizedBox.shrink()
      : PillButton(
          key: const ValueKey('this-month'),
          label: 'This month',
          icon: Icons.wb_sunny_rounded,
          onTap: () => ref.read(monthProvider.notifier).show(null),
          fill: sky.gold,
          ink: sky.goldInk,
        );
}

/// Six months, on the front hill. Swipe for earlier and later ones.
class MonthStrip extends ConsumerWidget {
  const MonthStrip({super.key, required this.sky});
  final Sky sky;

  static const _count = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(shownMonth), now = ref.watch(dateProvider).firstOfMonth;
    void go(Day month) => ref.read(monthProvider.notifier).show(month);
    int number(Day m) => m.year * 12 + m.month;
    // Whole groups of six that end with this month, so the months stay in their places while one is chosen.
    final behind = number(now) - number(shown), last = now.monthsLater(-(behind / _count).floor() * _count);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() > 200) go(shown.monthsLater(v < 0 ? _count : -_count));
      },
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Row(children: [for (var i = _count - 1; i >= 0; i--) Expanded(child: _month(last.monthsLater(-i), shown, now, go))]),
      ),
    );
  }

  Widget _month(Day m, Day shown, Day now, ValueChanged<Day> go) {
    final on = m == shown, ink = on ? sky.goldInk : Colors.white;
    return Semantics(
      button: true,
      selected: on,
      label: '${m.monthName} ${m.year}',
      excludeSemantics: true,
      onTap: () => go(m),
      child: Press(
        key: ValueKey('month-${m.number}'),
        borderRadius: BorderRadius.circular(16),
        onTap: () => go(m),
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: on ? sky.gold : null,
            borderRadius: BorderRadius.circular(16),
            border: m == now && !on ? Border.all(color: sky.gold, width: 2) : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(m.monthName.substring(0, 3), style: anek(19, weight: 700, color: ink)),
                const SizedBox(height: 2),
                Text('${m.year}', style: anek(15, weight: 600, color: ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Everything in it is there at once, so the search keeps its words when it is scrolled away.
Widget _block(List<Widget> children) => SliverToBoxAdapter(
  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
);

/// The balances, the card, the bars and what enters itself.
List<Widget> _summary(Book book, {required bool beside}) {
  final balances = book.accounts.from == null
      ? const <Widget>[SetUpMoney()]
      : beside
      ? const <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: BankBalance()),
              Expanded(
                child: Padding(padding: EdgeInsets.only(top: 10), child: CreditCard()),
              ),
            ],
          ),
        ]
      : const <Widget>[BankBalance(), CreditCard()];
  return [
    ...balances,
    if (beside)
      const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: UseChart()),
          Expanded(child: Repeating()),
        ],
      )
    else ...const [UseChart(), Repeating()],
  ];
}

class MoneyPhone extends ConsumerWidget {
  const MoneyPhone({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), book = ref.watch(bookProvider).value;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: PhoneHeader(
            titles: _titles(ref),
            short: true,
            onDate: () => _pickMonth(context, ref),
            back: _ThisMonth(sky: sky),
            views: const SizedBox(height: 48),
            buttons: [RoundButton(icon: Icons.settings_rounded, label: 'Settings', sky: sky, onTap: () => openSettings(context))],
            strip: MonthStrip(sky: sky),
          ),
        ),
        const SliverToBoxAdapter(child: BackupNudge()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: _Buttons(sky: sky, onSky: false),
          ),
        ),
        if (book != null) ...[
          const SliverToBoxAdapter(child: WaitingBills()),
          _block([..._summary(book, beside: false), const EntriesTop()]),
          const EntriesList(),
        ],
      ],
    );
  }
}

class MoneyWide extends ConsumerWidget {
  const MoneyWide({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), book = ref.watch(bookProvider).value;
    final titles = _titles(ref);
    Widget page(String name, List<Widget> slivers) => CustomScrollView(key: ValueKey(name), primary: false, slivers: slivers);
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final header = WideHeader(
          titles: titles,
          onDate: () => _pickMonth(context, ref),
          buttons: [
            // Three buttons go below each other before the month has too little room.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: math.max(200, box.maxWidth - 48 - 150 * scale)),
              child: _Buttons(sky: sky, onSky: true),
            ),
          ],
        );
        // Held sideways the numbers stay beside the list. Held upright all of it is one page.
        final sideways = box.maxWidth > box.maxHeight * 1.05 && box.maxWidth >= 300 + 460 * scale;
        final beside = box.maxWidth >= 200 + 540 * scale;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (box.maxHeight > 760)
              Stack(
                children: [
                  Positioned.fill(
                    child: SkyScene(sky: sky, ground: 4, gap: 90, spread: 2.4, scale: .8, words: wordsEnd(context)),
                  ),
                  Padding(padding: const EdgeInsets.only(bottom: 66), child: header),
                ],
              )
            else
              ColoredBox(color: sky.sky, child: header),
            Expanded(
              child: book == null
                  ? const SizedBox()
                  : sideways
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: page('money-numbers', [_block(_summary(book, beside: false))])),
                        Expanded(
                          child: page('money-entries', const [
                            SliverToBoxAdapter(child: WaitingBills()),
                            SliverToBoxAdapter(child: EntriesTop()),
                            EntriesList(),
                          ]),
                        ),
                      ],
                    )
                  : page('money-all', [
                      const SliverToBoxAdapter(child: WaitingBills()),
                      _block([..._summary(book, beside: beside), const EntriesTop()]),
                      const EntriesList(),
                    ]),
            ),
            const BackupNudge(),
            ColoredBox(
              color: sky.deep,
              child: BottomBar(
                back: _ThisMonth(sky: sky),
                strip: MonthStrip(sky: sky),
              ),
            ),
          ],
        );
      },
    );
  }
}
