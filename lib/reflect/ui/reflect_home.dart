import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/backup_nudge.dart';
import '../../app/controls.dart';
import '../../app/day_frame.dart';
import '../../app/frame.dart';
import '../../app/settings_page.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../core/db/database.dart' show newId;
import '../../theme/scene.dart';
import '../../theme/sky.dart';
import '../rules/reflection.dart';
import '../state.dart';
import 'reflection_card.dart';
import 'sheets.dart';
import 'writing_page.dart';

const _notYet = 'You can write about this day once it has begun.';

/// Asks for the time and opens an empty page.
Future<void> _write(BuildContext context, Day day) async {
  final root = lasting(context), span = await pickSpan(context, day);
  if (span != null && root.mounted) await openReflection(root, Reflection(id: newId(), day: day, span: span));
}

class _WriteButton extends ConsumerWidget {
  const _WriteButton({required this.fill, required this.ink});
  final Color fill, ink;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PillButton(
    key: const ValueKey('write'),
    label: 'Write',
    icon: Icons.edit_rounded,
    onTap: () => _write(context, ref.read(shownDay)),
    fill: fill,
    ink: ink,
  );
}

class ReflectPhone extends ConsumerWidget {
  const ReflectPhone({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), day = ref.watch(shownDay), all = ref.watch(dayReflections(day)).value;
    final later = day > ref.watch(todayProvider);
    return CustomScrollView(
      key: ValueKey(day),
      slivers: [
        SliverToBoxAdapter(
          child: PhoneHeader(
            titles: dayTitles(ref),
            short: true,
            views: const SizedBox(height: 48),
            buttons: [RoundButton(icon: Icons.settings_rounded, label: 'Settings', sky: sky, onTap: () => openSettings(context))],
            strip: WeekStrip(sky: sky),
          ),
        ),
        const SliverToBoxAdapter(child: BackupNudge()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Semantics(
                        header: true,
                        child: Text('Reflections', style: anek(30, weight: 700, width: 112, color: sky.ink, height: 1.05)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (!later) _WriteButton(fill: sky.action, ink: sky.actionInk),
              ],
            ),
          ),
        ),
        if (all != null && all.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
              child: Text(
                later ? _notYet : 'Nothing written yet. Press Write and choose the time, such as the last hour.',
                style: anek(18, color: sky.ink, height: 1.35),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          sliver: SliverList.builder(
            itemCount: all?.length ?? 0,
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ReflectionCard(key: ValueKey(all![i].id), reflection: all[i], lines: 6),
            ),
          ),
        ),
      ],
    );
  }
}

class _PartColumn extends ConsumerWidget {
  const _PartColumn({required this.part, required this.scrolls});
  final DayPart part;
  final bool scrolls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(shownDay), all = ref.watch(dayReflections(day)).value, parts = ref.watch(partsProvider);
    final here = [
      for (final r in all ?? const <Reflection>[])
        if (r.span.partIn(parts) == part) r,
    ];
    final later = day > ref.watch(todayProvider);
    return PartFrame(
      part: part,
      scrolls: scrolls,
      cards: [
        if (all != null && here.isEmpty && (!later || part == DayPart.morning))
          PartFrame.note(Sky.of(part), later ? _notYet : 'Nothing written'),
        for (final r in here)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ReflectionCard(key: ValueKey(r.id), reflection: r),
          ),
      ],
    );
  }
}

Widget _column(DayPart part, double width, bool scrolls) => _PartColumn(part: part, scrolls: scrolls);

class ReflectWide extends ConsumerWidget {
  const ReflectWide({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), later = ref.watch(shownDay) > ref.watch(todayProvider);
    WideHeader header({bool onSun = false}) => WideHeader(
      titles: dayTitles(ref),
      onSun: onSun,
      buttons: [if (!later) _WriteButton(fill: sky.gold, ink: sky.goldInk)],
    );
    final bar = BottomBar(strip: WeekStrip(sky: sky));
    return LayoutBuilder(
      builder: (context, box) {
        // The same places as on the Activity page, so nothing jumps when moving between them.
        final fourColumns = box.maxWidth >= 580 + MediaQuery.textScalerOf(context).scale(340) && box.maxHeight > 520;
        if (fourColumns) {
          return Stack(
            fit: StackFit.expand,
            children: [
              WideDay(header: header(onSun: true), top: (box.maxHeight * .3).clamp(150.0, 262.0), ground: 88, column: _column),
              Positioned(left: 0, right: 0, bottom: 0, child: Column(children: [const BackupNudge(), bar])),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (box.maxHeight > 640)
              Stack(
                children: [
                  Positioned.fill(
                    child: SkyScene(sky: sky, ground: 4, gap: 96, spread: 2.4, scale: .8, words: wordsEnd(context)),
                  ),
                  Padding(padding: const EdgeInsets.only(bottom: 74), child: header()),
                ],
              )
            else
              ColoredBox(color: sky.sky, child: header()),
            const Expanded(child: SquareDay(column: _column)),
            const BackupNudge(),
            ColoredBox(color: sky.deep, child: bar),
          ],
        );
      },
    );
  }
}
