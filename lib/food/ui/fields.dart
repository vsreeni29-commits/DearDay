import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/pen.dart';
import '../../theme/sky.dart';
import '../rules/food_emoji.dart';
import '../rules/label.dart';
import '../rules/nutrients.dart';
import '../state.dart';

/// A field without a label of its own, with a name for a screen reader.
class Named extends StatelessWidget {
  const Named(this.name, {super.key, required this.child});
  final String name;
  final Widget child;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(label: name, child: child),
  );
}

/// Says below a field what is still wrong.
class Wrong extends StatelessWidget {
  const Wrong(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Text(text, style: anek(18, weight: 650, color: Theme.of(context).colorScheme.error)),
    ),
  );
}

/// Keeps a number and its unit on one line: "237 g", "1:15 pm".
String together(String text) => text.replaceAllMapped(RegExp(r'(\d) (g|ml|mg|mcg|kcal|kg|cm|am|pm)\b'), (m) => '${m[1]}\u00A0${m[2]}');

/// The edge of a field with its name inside it, above what is written.
class _Edge extends OutlineInputBorder {
  const _Edge({super.borderSide, super.borderRadius});
  @override
  bool get isOutline => false;
  @override
  _Edge copyWith({BorderSide? borderSide, BorderRadius? borderRadius, double? gapPadding}) =>
      _Edge(borderSide: borderSide ?? this.borderSide, borderRadius: borderRadius ?? this.borderRadius);
  // The edge has no gap, because the name does not stand on it.
  @override
  void paint(Canvas canvas, Rect rect, {double? gapStart, double gapExtent = 0, double gapPercentage = 0, TextDirection? textDirection}) =>
      super.paint(canvas, rect, textDirection: textDirection);
}

/// How the fields of this page look: their name always stands inside, above what is written.
InputDecoration named(BuildContext context, String label, {String? hint, String? unit, TextStyle? unitStyle}) => InputDecoration(
  labelText: label,
  hintText: hint,
  floatingLabelBehavior: FloatingLabelBehavior.always,
  contentPadding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
  border: _Edge(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
  focusedBorder: _Edge(
    borderRadius: BorderRadius.circular(20),
    borderSide: BorderSide(color: SkyScope.of(context).action, width: 2.5),
  ),
  suffixText: unit,
  suffixStyle: unitStyle,
);

/// Ordinary words, to type or to write by hand.
class WordField extends StatelessWidget {
  const WordField({super.key, required this.name, required this.label, required this.text, this.hint, this.onChanged, this.digits = false});
  final String name, label;
  final String? hint;
  final TextEditingController text;
  final ValueChanged<String>? onChanged;
  final bool digits;

  @override
  Widget build(BuildContext context) => TextField(
    stylusHandwritingEnabled: false, // PenWriting does this
    key: ValueKey(name),
    controller: text,
    keyboardType: digits ? const NumberOrPen() : TextInputType.text,
    textCapitalization: digits ? TextCapitalization.none : TextCapitalization.sentences,
    inputFormatters: [LengthLimitingTextInputFormatter(digits ? 20 : 120)],
    textInputAction: TextInputAction.next,
    style: anek(21, weight: 650, color: SkyScope.of(context).ink),
    decoration: named(context, label, hint: hint),
    onChanged: onChanged,
  );
}

/// A number such as 12.5. Left empty it is none, which is something else than zero.
class NumberField extends StatefulWidget {
  const NumberField({
    super.key,
    required this.name,
    required this.label,
    required this.value,
    required this.onChanged,
    this.unit = '',
    this.hint,
    this.help,
    this.last = false,
  });
  final String name, label, unit;

  /// Stands in the field while it is empty.
  final String? hint;
  final String? help;
  final double? value;
  final bool last;

  /// The text is wrong when it is there and is no number.
  final void Function(double? value, bool wrong) onChanged;

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  late final _text = TextEditingController(text: widget.value == null ? '' : plainNumber(widget.value!));
  bool _wrong = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), style = anek(21, weight: 650, color: s.ink);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          stylusHandwritingEnabled: false, // PenWriting does this
          key: ValueKey(widget.name),
          controller: _text,
          keyboardType: const NumberOrPen(decimal: true),
          inputFormatters: [LengthLimitingTextInputFormatter(10)],
          selectAllOnFocus: true,
          textInputAction: widget.last ? TextInputAction.done : TextInputAction.next,
          style: style,
          decoration: named(
            context,
            widget.label,
            hint: widget.hint,
            unit: widget.unit,
            unitStyle: style.copyWith(color: s.soft),
          ),
          onChanged: (text) {
            final value = parseValue(text);
            setState(() => _wrong = value == null && text.trim().isNotEmpty);
            widget.onChanged(value, _wrong);
          },
        ),
        if (_wrong)
          const Wrong('Write a number, such as 12.5.')
        else if (widget.help case final help?)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(help, style: Theme.of(context).textTheme.bodySmall),
          ),
      ],
    );
  }
}

/// The picture of a food: its photo, or a sign that goes by its name.
class FoodSign extends ConsumerWidget {
  const FoodSign({super.key, required this.name, this.photo, this.size = 48});
  final String name;
  final String? photo;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sign = Center(
      child: Text(foodEmoji(name), style: emojiStyle(size * .62), textScaler: TextScaler.noScaling),
    );
    final bytes = photo == null ? null : ref.watch(photoProvider(photo!)).value;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: bytes == null
            ? sign
            : ClipRRect(
                borderRadius: BorderRadius.circular(size * .28),
                child: Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  cacheWidth: (size * 1.5 * MediaQuery.devicePixelRatioOf(context)).round(),
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => sign,
                ),
              ),
      ),
    );
  }
}

/// A row with a sign, words, and something at its end.
class FoodRow extends StatelessWidget {
  const FoodRow({
    super.key,
    required this.name,
    required this.below,
    this.end,
    this.endBelow,
    required this.onTap,
    this.button,
    this.photo,
  });
  final String name, below;
  final String? end, endBelow, photo;
  final VoidCallback onTap;
  final Widget? button;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    // With large text on a phone the number stands below the name.
    final large = MediaQuery.sizeOf(context).width < 340 * MediaQuery.textScalerOf(context).scale(1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Theme.of(context).inputDecorationTheme.fillColor,
        borderRadius: BorderRadius.circular(22),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
                    child: Row(
                      children: [
                        FoodSign(name: name, photo: photo, size: 44),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: anek(19, weight: 650, color: s.ink, height: 1.2)),
                              if (below.isNotEmpty) Text(together(below), style: anek(16, color: s.soft, height: 1.25)),
                              if (end != null && large)
                                Wrap(
                                  spacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(end!, style: anek(18, weight: 650, color: s.ink)),
                                    if (endBelow case final words?) Text(words, style: anek(15, color: s.soft)),
                                  ],
                                ),
                            ],
                          ),
                        ),
                        if (!large)
                          if (end case final end?) ...[
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(end, style: anek(18, weight: 650, color: s.ink)),
                                if (endBelow case final words?) Text(words, style: anek(15, color: s.soft)),
                              ],
                            ),
                          ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ?button,
          ],
        ),
      ),
    );
  }
}

/// The nutrients of something, as a table of two columns. What is missing says so.
class ValuesTable extends StatelessWidget {
  const ValuesTable({super.key, required this.values, required this.groups});
  final Values values;
  final List<NutrientGroup> groups;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in groups)
          for (final n in Nutrient.of(g))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              child: WordsAndNumber(
                between: 12,
                words: Text(n.label, style: anek(17, color: s.ink)),
                number: Text(
                  values[n] == null ? 'Not measured' : n.show(values[n]!),
                  style: anek(17, weight: values[n] == null ? 400 : 650, color: values[n] == null ? s.soft : s.ink),
                ),
              ),
            ),
      ],
    );
  }
}

/// The title of a part of the page with its button. With large text on a phone the button stands below the words.
class TitleAndButton extends StatelessWidget {
  const TitleAndButton({super.key, required this.title, required this.below, required this.button});
  final String title, below;
  final Widget button;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth >= 300 * MediaQuery.textScalerOf(context).scale(1)) return PaneTitle(title: title, below: below, trailing: button);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PaneTitle(title: title, below: below),
          Padding(padding: const EdgeInsets.fromLTRB(22, 0, 16, 10), child: button),
        ],
      );
    },
  );
}

/// Opens and closes the part below it.
class More extends StatelessWidget {
  const More({super.key, required this.name, required this.label, required this.open, required this.onTap});
  final String name, label;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      widthFactor: 1,
      child: TextButton.icon(
        key: ValueKey(name),
        style: const ButtonStyle(padding: WidgetStatePropertyAll(EdgeInsets.all(6))),
        onPressed: onTap,
        icon: Icon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: s.ink),
        label: Text(label, style: anek(18, weight: 700, color: s.ink)),
      ),
    );
  }
}

/// A button that only is words with a sign.
class QuietButton extends StatelessWidget {
  const QuietButton({super.key, required this.name, required this.label, required this.icon, required this.onTap, this.danger = false});

  /// The key of the button itself.
  final String name;
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colour = danger ? Theme.of(context).colorScheme.error : SkyScope.of(context).ink;
    return Align(
      alignment: Alignment.centerLeft,
      widthFactor: 1,
      child: TextButton.icon(
        key: ValueKey(name),
        style: const ButtonStyle(padding: WidgetStatePropertyAll(EdgeInsets.all(6))),
        onPressed: onTap,
        icon: Icon(icon, color: colour),
        label: Text(label, style: anek(18, weight: 700, color: colour)),
      ),
    );
  }
}
