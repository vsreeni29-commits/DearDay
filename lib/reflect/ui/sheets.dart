import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/press.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/span.dart';

/// Asks which stretch of [day] it is about. Null when it is closed without an answer.
Future<Span?> pickSpan(BuildContext context, Day day, {Span? current}) async {
  Span? chosen;
  await openSheet(context, _SpanSheet(day: day, current: current, onChosen: (s) => chosen = s));
  return chosen;
}

class _SpanSheet extends ConsumerStatefulWidget {
  const _SpanSheet({required this.day, required this.current, required this.onChosen});
  final Day day;
  final Span? current;
  final ValueChanged<Span> onChosen;

  @override
  ConsumerState<_SpanSheet> createState() => _SpanSheetState();
}

class _SpanSheetState extends ConsumerState<_SpanSheet> {
  late final parts = ref.read(partsProvider);

  /// Minutes from the day's midnight, or null when the day is over.
  late final int? now = widget.day == ref.read(todayProvider) ? minuteOn(widget.day, ref.read(nowSource)()) : null;
  late Span own = widget.current ?? (now == null ? const Span(540, 600) : Span.last(60, now: now!));

  void _choose(Span span) {
    widget.onChosen(span);
    Navigator.pop(context);
  }

  Future<void> _pick({required bool from}) async {
    final t = await pickTime(context, from ? own.from : own.to, help: from ? 'From' : 'To');
    if (t == null || !mounted) return;
    setState(() => own = Span.between(from ? t : own.from % minutesInDay, from ? own.to % minutesInDay : t, parts: parts, now: now));
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), narrow = MediaQuery.textScalerOf(context).scale(16) > 22;
    Widget choices(List<(String, Span)> all) => LayoutBuilder(
      builder: (context, box) => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final (name, span) in all)
            SizedBox(
              width: narrow ? box.maxWidth : (box.maxWidth - 10) / 2,
              child: Material(
                color: s.gold,
                borderRadius: BorderRadius.circular(20),
                child: Press(
                  key: ValueKey('span-$name'),
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _choose(span),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: anek(19, weight: 700, color: s.goldInk)),
                        Text(span.label, style: anek(16, weight: 500, color: s.goldInk)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              widget.current == null ? 'What do you want to write about?' : 'Which time is it about?',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          if (now case final now?) ...[
            const FieldLabel('The last'),
            choices([
              for (final (name, minutes) in const [('15 minutes', 15), ('30 minutes', 30), ('1 hour', 60), ('2 hours', 120)])
                (name, Span.last(minutes, now: now)),
            ]),
          ],
          FieldLabel(now == null ? 'A part of ${widget.day.weekdayName}' : 'A part of today'),
          choices([for (final p in partsBegun(parts, now)) (p.label, Span.part(p, parts))]),
          const FieldLabel('Or choose the times'),
          Pair(
            FieldButton(
              key: const ValueKey('span-from'),
              label: 'From',
              value: clock(own.from),
              icon: Icons.schedule_rounded,
              onTap: () => _pick(from: true),
            ),
            FieldButton(
              key: const ValueKey('span-to'),
              label: 'To',
              value: clock(own.to),
              icon: Icons.schedule_rounded,
              onTap: () => _pick(from: false),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const ValueKey('span-own'),
            onPressed: () => _choose(own),
            child: Text('${widget.current == null ? 'Write about' : 'Use'} ${own.label}', textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

const moods = {
  '😊': 'Happy', '🤩': 'Excited', '🥰': 'Loved', '😌': 'Calm', '😎': 'Proud', '🙂': 'Okay', //
  '😴': 'Tired', '😢': 'Sad', '😟': 'Worried', '😠': 'Angry', '😤': 'Frustrated', '🤒': 'Unwell',
};

/// Asks how it felt. The answer holds null for "No mood". No answer when it is closed.
Future<(String?,)?> pickMood(BuildContext context, String? current) async {
  (String?,)? chosen;
  await openSheet(context, _MoodSheet(current: current, onChosen: (m) => chosen = (m,)));
  return chosen;
}

class _MoodSheet extends StatelessWidget {
  const _MoodSheet({required this.current, required this.onChosen});
  final String? current;
  final ValueChanged<String?> onChosen;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), wide = MediaQuery.textScalerOf(context).scale(15);
    void choose(String? mood) {
      onChosen(mood);
      Navigator.pop(context);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Semantics(header: true, child: Text('How did you feel?', style: Theme.of(context).textTheme.headlineSmall)),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final MapEntry(key: face, value: name) in moods.entries)
                Semantics(
                  button: true,
                  selected: face == current,
                  label: name,
                  excludeSemantics: true,
                  onTap: () => choose(face),
                  child: Press(
                    key: ValueKey('mood-$name'),
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => choose(face),
                    child: Container(
                      width: wide * 5.6 + 14,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: face == current ? s.action : Colors.transparent, width: 2.5),
                      ),
                      child: Column(
                        children: [
                          Text(face, style: emojiStyle(38), textScaler: TextScaler.noScaling),
                          const SizedBox(height: 2),
                          Text(name, style: anek(15, weight: 550, color: s.ink)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () async {
              final e = await pickEmoji(context);
              if (e != null && context.mounted) choose(e);
            },
            child: const Text('More emoji'),
          ),
          if (current != null) ...[const SizedBox(height: 10), OutlinedButton(onPressed: () => choose(null), child: const Text('No mood'))],
        ],
      ),
    );
  }
}
