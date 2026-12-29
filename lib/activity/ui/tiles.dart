import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/model.dart';
import '../rules/schedule.dart';
import 'activity_sheet.dart';

/// "6:00 to 6:30 am", or what happened instead.
String timeLine(Occurrence o, DateTime now) {
  if (o.mark == Mark.skipped) return 'Skipped';
  if (o.mark == Mark.done && o.actualStart != null) {
    return 'Done ${clockRange(o.actualStart!, o.actualStart! + (o.actualLength ?? o.details.length))}';
  }
  if (o.mark == Mark.open && o.runningAt(now)) return 'Now, until ${clock(o.details.end)}';
  return clockRange(o.details.start, o.details.end);
}

bool isNow(Occurrence o, DateTime now) => o.mark == Mark.open && o.runningAt(now);

String? overlapLine(List<Occurrence>? others) => others == null || others.isEmpty
    ? null
    : others.length == 1
    ? 'Overlaps ${others.single.details.name}'
    : 'Overlaps ${others.length} others';

void toggleDone(WidgetRef ref, Occurrence o) => ref.read(activityStore).mark(o, o.mark == Mark.done ? Mark.open : Mark.done);

class _Lines extends StatelessWidget {
  const _Lines(this.o, this.now, this.overlaps, {required this.name, required this.small, this.room = double.infinity});
  final Occurrence o;
  final DateTime now;
  final List<Occurrence>? overlaps;
  final TextStyle name, small;
  final double room;

  @override
  Widget build(BuildContext context) {
    final skipped = o.mark == Mark.skipped, warning = overlapLine(overlaps);
    final name = wholeWords(context, o.details.name, this.name, room);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(o.details.name, style: skipped ? name.copyWith(decoration: TextDecoration.lineThrough) : name),
        const SizedBox(height: 2),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: timeLine(o, now)),
              if (o.details.lead != null && o.mark == Mark.open)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Icon(Icons.notifications_rounded, size: 17, color: small.color, semanticLabel: 'Reminder on'),
                  ),
                ),
            ],
          ),
          style: small,
        ),
        if (warning != null) Text(warning, style: small.copyWith(fontVariations: const [FontVariation('wght', 650)])),
      ],
    );
  }
}

/// One activity on the phone: a coloured emoji, the name, and a tick.
class ActivityRow extends ConsumerWidget {
  const ActivityRow({super.key, required this.occurrence, required this.sky, this.overlaps});
  final Occurrence occurrence;
  final Sky sky;
  final List<Occurrence>? overlaps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = occurrence, now = ref.watch(clockProvider), current = isNow(o, now);
    final ink = current ? sky.nowInk : sky.ink;
    return Material(
      color: current ? sky.now : Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        key: ValueKey('open-${o.key}'),
        borderRadius: BorderRadius.circular(24),
        onTap: () => openActivity(context, ref, o),
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, current ? 14 : 10, 14, current ? 14 : 10),
          child: Row(
            children: [
              if (current)
                SizedBox(
                  width: 52,
                  child: ExcludeSemantics(
                    child: Text(o.details.emoji, style: emojiStyle(38), textScaler: TextScaler.noScaling, textAlign: TextAlign.center),
                  ),
                )
              else
                EmojiTile(emoji: o.details.emoji, colour: o.details.colour, faded: o.mark == Mark.skipped),
              const SizedBox(width: 14),
              Expanded(
                child: _Lines(
                  o,
                  now,
                  overlaps,
                  name: current
                      ? anek(23, weight: 700, width: 108, color: ink, height: 1.1)
                      : anek(20, weight: 650, color: ink, height: 1.15),
                  small: anek(16, weight: current ? 500 : 400, color: current ? ink : sky.soft),
                ),
              ),
              const SizedBox(width: 8),
              TickButton(
                key: ValueKey('tick-${o.key}'),
                name: o.details.name,
                done: o.mark == Mark.done,
                ring: current ? sky.nowInk : sky.soft,
                fill: sky.tick,
                ink: sky.tickInk,
                onTap: () => toggleDone(ref, o),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmojiTile extends StatelessWidget {
  const EmojiTile({super.key, required this.emoji, required this.colour, this.size = 52, this.faded = false});
  final String emoji;
  final int colour;
  final double size;
  final bool faded;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Opacity(
      opacity: faded ? .45 : 1,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: cardColours[colour % cardColours.length], borderRadius: BorderRadius.circular(size * .35)),
        child: Text(emoji, style: emojiStyle(size * .54), textScaler: TextScaler.noScaling),
      ),
    ),
  );
}

/// One activity on a wide screen: a coloured card on the sky.
class ActivityCard extends ConsumerWidget {
  const ActivityCard({super.key, required this.occurrence, required this.sky, required this.width, this.overlaps});
  final Occurrence occurrence;
  final Sky sky;
  final double width;
  final List<Occurrence>? overlaps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = occurrence, now = ref.watch(clockProvider), current = isNow(o, now);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: current ? [BoxShadow(color: sky.sun, spreadRadius: 5)] : null,
      ),
      child: Material(
        color: current ? Colors.white : cardColours[o.details.colour % cardColours.length],
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          key: ValueKey('open-${o.key}'),
          borderRadius: BorderRadius.circular(26),
          onTap: () => openActivity(context, ref, o),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 78),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Text(o.details.emoji, style: emojiStyle(29), textScaler: TextScaler.noScaling),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Lines(
                      o,
                      now,
                      overlaps,
                      room: width - 122, // beside the emoji and the tick
                      name: anek(18.5, weight: 700, width: 90, color: cardInk, height: 1.1),
                      small: anek(15, weight: 480, width: 84, color: cardInk),
                    ),
                  ),
                  const SizedBox(width: 4),
                  TickButton(
                    key: ValueKey('tick-${o.key}'),
                    name: o.details.name,
                    done: o.mark == Mark.done,
                    ring: cardInk,
                    fill: cardInk,
                    ink: Colors.white,
                    onTap: () => toggleDone(ref, o),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The days in the app grouped into the four parts.
Map<DayPart, List<Occurrence>> byPart(Schedule schedule, List<Occurrence> all) {
  final result = {for (final p in DayPart.values) p: <Occurrence>[]};
  for (final o in all) {
    result[partOn(schedule, o.from)]!.add(o);
  }
  return result;
}
