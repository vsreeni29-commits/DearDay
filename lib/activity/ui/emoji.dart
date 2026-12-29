import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../theme/sky.dart';

typedef EmojiEntry = ({String emoji, String words});

/// Everyday activities, including ones the general list does not know.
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
                    child: TextField(
                      stylusHandwritingEnabled: false, // PenWriting does this
                      decoration: const InputDecoration(hintText: 'Search emoji', prefixIcon: Icon(Icons.search_rounded)),
                      onChanged: (t) => setState(() => text = t),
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
