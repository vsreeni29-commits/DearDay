import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/sky.dart';
import 'controls.dart';
import 'press.dart';

const defaultEmoji = '⭐';

typedef EmojiEntry = ({String emoji, String words});

/// Everyday activities and wishes, including ones the general list does not know.
const _everyday = {
  'yoga': '🧘', 'meditation': '🧘', 'meditate': '🧘', 'walk': '🚶', 'run': '🏃', 'jog': '🏃', 'gym': '🏋️', 'workout': '🏋️', //
  'exercise': '🏋️', 'stretch': '🤸', 'swim': '🏊', 'cycle': '🚴', 'cycling': '🚴', 'badminton': '🏸', 'cricket': '🏏', 'football': '⚽',
  'breakfast': '🍳', 'lunch': '🍛', 'dinner': '🥗', 'snack': '🍎', 'tea': '🫖', 'chai': '🫖', 'coffee': '☕', 'cook': '🍳', 'cooking': '🍳',
  'water': '💧', 'work': '💻', 'office': '💼', 'meeting': '👥', 'review': '📊', 'study': '📚', 'class': '🎓', 'read': '📖', 'reading': '📖',
  'write': '✍️',
  'journal': '✍️',
  'reflections': '✍️',
  'plan': '🗓️',
  'call': '📞',
  'phone': '📞',
  'home': '🏠',
  'clean': '🧹',
  'cleaning': '🧹',
  'laundry': '🧺', 'dishes': '🍽️', 'shopping': '🛒', 'groceries': '🛒', 'bills': '🧾', 'bank': '🏦', 'doctor': '🩺', 'dentist': '🦷',
  'medicine': '💊', 'bath': '🛁', 'shower': '🚿', 'sleep': '😴', 'nap': '😴', 'wake': '⏰', 'prayer': '🙏', 'pray': '🙏', 'temple': '🛕',
  'puja': '🪔', 'pooja': '🪔', 'music': '🎵', 'guitar': '🎸', 'movie': '🎬', 'tv': '📺', 'game': '🎮', 'games': '🎮', 'family': '👪',
  'friends': '🥳', 'party': '🥳', 'birthday': '🎂', 'travel': '🚆', 'commute': '🚌', 'drive': '🚗', 'flight': '✈️', 'garden': '🪴',
  'plants': '🪴', 'dog': '🐕', 'cat': '🐈', 'baby': '👶', 'kids': '🧒', 'school': '🏫', 'paint': '🎨', 'draw': '🎨', 'dance': '💃',
  'car': '🚗',
  'bike': '🏍️',
  'scooter': '🛵',
  'bicycle': '🚲',
  'house': '🏡',
  'flat': '🏢',
  'wedding': '💍',
  'trip': '🏔️',
  'holiday': '🏖️', //
  'vacation': '🏖️', 'laptop': '💻', 'mobile': '📱', 'camera': '📷', 'gold': '🪙', 'education': '🎓', 'college': '🎓', 'emergency': '☔',
  'sofa': '🛋️', 'furniture': '🛋️', 'loan': '🏦', 'emi': '🏦', 'gift': '🎁',
};

class EmojiIndex {
  EmojiIndex(this.groups);
  factory EmojiIndex.parse(String text) => EmojiIndex({
    for (final MapEntry(:key, :value) in (jsonDecode(text) as Map<String, dynamic>).entries)
      key: [for (final e in value as List) (emoji: e[0] as String, words: e[1] as String)],
  });
  final Map<String, List<EmojiEntry>> groups;

  /// Emoji whose words start with every word typed, best matches first.
  List<String> search(String text, {int limit = 80}) {
    final typed = _words(text);
    if (typed.isEmpty) return const [];
    final found = <String>{
      for (final w in typed)
        for (final MapEntry(:key, :value) in _everyday.entries)
          if (key == w || (w.length > 2 && key.startsWith(w))) value,
    };
    final exact = <String>[], partly = <String>[];
    for (final e in groups.values.expand((g) => g)) {
      final words = e.words.split(' ');
      if (!typed.every((t) => words.any((w) => w.startsWith(t)))) continue;
      (typed.every(words.contains) ? exact : partly).add(e.emoji);
    }
    return (found
          ..addAll(exact)
          ..addAll(partly))
        .take(limit)
        .toList();
  }

  /// A few emoji that suit an activity's name.
  List<String> suggest(String name) {
    final words = _words(name).where((w) => w.length > 2);
    return <String>{for (final w in words) ?_everyday[w], for (final w in words) ...search(w, limit: 4)}.take(6).toList();
  }

  static List<String> _words(String t) => t.toLowerCase().split(RegExp('[^a-z0-9]+')).where((w) => w.isNotEmpty).toList();
}

final emojiIndex = FutureProvider(
  (_) async => EmojiIndex.parse(utf8.decode((await rootBundle.load('assets/emoji.json')).buffer.asUint8List())),
);

/// Lets the owner pick any emoji. Returns null when closed.
Future<String?> pickEmoji(BuildContext context) => openPanel<String>(context, const _EmojiPicker());

class _EmojiPicker extends ConsumerStatefulWidget {
  const _EmojiPicker();
  @override
  ConsumerState<_EmojiPicker> createState() => _EmojiPickerState();
}

class _EmojiPickerState extends ConsumerState<_EmojiPicker> {
  String text = '';

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(emojiIndex).value;
    final found = index?.search(text) ?? const [];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, size: 28), tooltip: 'Close'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Named(
                      'Search emoji',
                      child: TextField(
                        stylusHandwritingEnabled: false, // PenWriting does this
                        key: const ValueKey('emoji-search'),
                        decoration: const InputDecoration(hint: Hint('Search emoji'), prefixIcon: Icon(Icons.search_rounded)),
                        onChanged: (t) => setState(() => text = t),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: index == null
                  ? const SizedBox()
                  : text.trim().isNotEmpty && found.isEmpty
                  ? Center(child: Text('No emoji matches "${text.trim()}".'))
                  : CustomScrollView(
                      slivers: [
                        if (found.isNotEmpty)
                          _grid(found)
                        else
                          for (final MapEntry(key: name, value: all) in index.groups.entries) ...[
                            SliverToBoxAdapter(
                              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: FieldLabel(name)),
                            ),
                            _grid([for (final e in all) e.emoji]),
                          ],
                        const SliverToBoxAdapter(child: SizedBox(height: 24)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _grid(List<String> all) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    sliver: SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 60, mainAxisExtent: 56),
      itemCount: all.length,
      itemBuilder: (context, i) => InkResponse(
        key: ValueKey('emoji-${all[i]}'),
        onTap: () => Navigator.pop(context, all[i]),
        child: Center(
          child: Text(all[i], style: emojiStyle(32), textScaler: TextScaler.noScaling),
        ),
      ),
    ),
  );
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

/// Emoji, name and colour, for everything that has them.
class NameFields extends ConsumerStatefulWidget {
  const NameFields({
    super.key,
    required this.name,
    required this.emoji,
    required this.colour,
    required this.hint,
    required this.onChanged,
    this.usual = defaultEmoji,
    this.autofocus,
  });

  /// [usual] is the emoji for a name that suits none.
  final String name, emoji, hint, usual;

  /// Whether to write at once. Without it, when there is no name yet.
  final bool? autofocus;
  final int colour;
  final void Function(String name, String emoji, int colour) onChanged;

  @override
  ConsumerState<NameFields> createState() => _NameFieldsState();
}

class _NameFieldsState extends ConsumerState<NameFields> {
  late final _name = TextEditingController(text: widget.name);
  late bool _ownEmoji = widget.name.isNotEmpty;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _set({String? name, String? emoji, int? colour}) =>
      widget.onChanged(name ?? widget.name, emoji ?? widget.emoji, colour ?? widget.colour);

  /// An emoji that was chosen stays, whatever is written afterwards.
  void _choose(String emoji) {
    _ownEmoji = true;
    _set(emoji: emoji);
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    final suggestions = ref.watch(emojiIndex).value?.suggest(widget.name) ?? const <String>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              label: 'Emoji. Press to change',
              child: Press(
                key: const ValueKey('emoji'),
                borderRadius: BorderRadius.circular(23),
                onTap: () async {
                  final e = await pickEmoji(context);
                  if (e != null) _choose(e);
                },
                child: EmojiTile(emoji: widget.emoji, colour: widget.colour, size: 66),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Named(
                widget.hint,
                child: TextField(
                  stylusHandwritingEnabled: false, // PenWriting does this
                  key: const ValueKey('name'),
                  controller: _name,
                  autofocus: widget.autofocus ?? widget.name.isEmpty,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 60,
                  buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
                  style: anek(21, weight: 650, color: s.ink),
                  decoration: InputDecoration(hint: Hint(widget.hint)),
                  onChanged: (t) {
                    final best = _ownEmoji ? null : (ref.read(emojiIndex).value?.suggest(t).firstOrNull ?? widget.usual);
                    _set(name: t, emoji: best);
                  },
                ),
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
                    selected: e == widget.emoji,
                    label: 'Use $e',
                    excludeSemantics: true,
                    onTap: () => _choose(e),
                    child: InkResponse(
                      onTap: () => _choose(e),
                      child: Container(
                        width: 50,
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: e == widget.emoji ? s.action : Colors.transparent, width: 2.5),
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
                selected: i == widget.colour,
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
                      border: Border.all(color: i == widget.colour ? s.ink : Colors.transparent, width: 2.5),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: cardColours[i]),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
