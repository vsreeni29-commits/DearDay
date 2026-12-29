import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/state.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/model.dart';
import 'emoji.dart';
import 'tiles.dart';

const defaultEmoji = '⭐';

const _leads = {
  null: 'Off',
  0: 'At the start',
  5: '5 min before',
  10: '10 min before',
  15: '15 min before',
  30: '30 min before',
  60: '1 hr before',
};

/// The fields every activity has, wherever it is used.
class DetailsForm extends ConsumerStatefulWidget {
  const DetailsForm({super.key, required this.value, required this.onChanged, this.offset = 0, this.afterName, this.warning});
  final Details value;
  final ValueChanged<Details> onChanged;

  /// Minutes between the date the activity is stored under and the day it shows on.
  /// This is only not zero after the start of Morning was changed.
  final int offset;

  /// Shown between the name and the times, such as the date.
  final Widget? afterName;
  final String? warning;

  @override
  ConsumerState<DetailsForm> createState() => _DetailsFormState();
}

class _DetailsFormState extends ConsumerState<DetailsForm> {
  late final _name = TextEditingController(text: widget.value.name);
  late final _note = TextEditingController(text: widget.value.note);
  late bool _ownEmoji = widget.value.name.isNotEmpty;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  Details get d => widget.value;

  void _set({String? name, String? emoji, int? colour, int? start, int? length, String? note, int? Function()? lead}) => widget.onChanged(
    Details(
      name: name ?? d.name,
      emoji: emoji ?? d.emoji,
      colour: colour ?? d.colour,
      start: start ?? d.start,
      length: length ?? d.length,
      note: note ?? d.note,
      lead: lead == null ? d.lead : lead(),
    ),
  );

  Future<void> _pickStart() async {
    final t = await pickTime(context, d.start, help: 'Starts at');
    if (t != null) _set(start: ref.read(partsProvider).startOn(t) + widget.offset);
  }

  Future<void> _pickEnd() async {
    final t = await pickTime(context, d.end, help: 'Ends at');
    if (t == null) return;
    // An earlier clock time means it ends after midnight.
    final length = (t - d.start) % minutesInDay;
    if (length > 0) _set(length: length);
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    final suggestions = ref.watch(emojiIndex).value?.suggest(d.name) ?? const <String>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              button: true,
              label: 'Emoji. Press to change',
              child: InkWell(
                key: const ValueKey('emoji'),
                borderRadius: BorderRadius.circular(23),
                onTap: () async {
                  final e = await pickEmoji(context);
                  if (e == null) return;
                  _ownEmoji = true;
                  _set(emoji: e);
                },
                child: EmojiTile(emoji: d.emoji, colour: d.colour, size: 66),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                stylusHandwritingEnabled: false, // PenWriting does this
                key: const ValueKey('name'),
                controller: _name,
                autofocus: d.name.isEmpty,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 60,
                buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
                style: anek(21, weight: 650, color: s.ink),
                decoration: const InputDecoration(hintText: 'What will you do?'),
                onChanged: (t) {
                  final best = _ownEmoji ? null : (ref.read(emojiIndex).value?.suggest(t).firstOrNull ?? defaultEmoji);
                  _set(name: t, emoji: best);
                },
              ),
            ),
          ],
        ),
        if (suggestions.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              children: [
                for (final e in suggestions)
                  Semantics(
                    button: true,
                    selected: e == d.emoji,
                    label: 'Use $e',
                    excludeSemantics: true,
                    onTap: () => _set(emoji: e),
                    child: InkResponse(
                      onTap: () {
                        _ownEmoji = true;
                        _set(emoji: e);
                      },
                      child: Container(
                        width: 50,
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: e == d.emoji ? s.action : Colors.transparent, width: 2.5),
                        ),
                        child: Text(e, style: emojiStyle(28), textScaler: TextScaler.noScaling),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          children: [
            for (var i = 0; i < cardColours.length; i++)
              Semantics(
                button: true,
                selected: i == d.colour,
                label: cardColourNames[i],
                excludeSemantics: true,
                onTap: () => _set(colour: i),
                child: InkResponse(
                  onTap: () => _set(colour: i),
                  child: Container(
                    width: 50,
                    height: 50,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: i == d.colour ? s.ink : Colors.transparent, width: 2.5),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: cardColours[i]),
                    ),
                  ),
                ),
              ),
          ],
        ),
        ?widget.afterName,
        const FieldLabel('Time'),
        _Pair(
          FieldButton(key: const ValueKey('start'), label: 'Starts', value: clock(d.start), onTap: _pickStart),
          FieldButton(key: const ValueKey('end'), label: 'Ends', value: clock(d.end), onTap: _pickEnd),
        ),
        const SizedBox(height: 10),
        Pills(
          options: {
            for (final m in {15, 30, 45, 60, 90, 120, d.length}.toList()..sort()) m: lengthLabel(m),
          },
          value: d.length,
          onChanged: (m) => _set(length: m),
        ),
        if (widget.warning != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_rounded, color: s.ink),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(widget.warning!, style: anek(17, weight: 600, color: s.ink)),
                ),
              ],
            ),
          ),
        const FieldLabel('Reminder'),
        Pills<int?>(
          options: _leads,
          value: d.lead,
          onChanged: (v) => _set(lead: () => v),
        ),
        const FieldLabel('Note'),
        TextField(
          stylusHandwritingEnabled: false, // PenWriting does this
          key: const ValueKey('note'),
          controller: _note,
          minLines: 2,
          maxLines: 5,
          maxLength: 500,
          buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
          textCapitalization: TextCapitalization.sentences,
          style: anek(18, color: s.ink, height: 1.3),
          decoration: const InputDecoration(hintText: 'Anything to remember'),
          onChanged: (t) => _set(note: t),
        ),
      ],
    );
  }
}

/// Two fields beside each other, or below each other when the text is large.
class _Pair extends StatelessWidget {
  const _Pair(this.a, this.b);
  final Widget a, b;
  @override
  Widget build(BuildContext context) => MediaQuery.textScalerOf(context).scale(16) > 22
      ? Column(children: [a, const SizedBox(height: 10), b])
      : Row(
          children: [
            Expanded(child: a),
            const SizedBox(width: 10),
            Expanded(child: b),
          ],
        );
}
