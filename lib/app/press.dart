import 'package:material_ui/material_ui.dart';

/// Something that can be pressed, and that a screen reader calls a button. Flutter's own InkWell can be pressed but does
/// not say so, which leaves someone who does not see the page guessing.
class Press extends StatelessWidget {
  const Press({super.key, required this.onTap, this.borderRadius, this.customBorder, required this.child});
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final ShapeBorder? customBorder;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap == null ? null : true,
    child: InkWell(onTap: onTap, borderRadius: borderRadius, customBorder: customBorder, child: child),
  );
}

/// A field without a label of its own, with a name for a screen reader. It keeps this name from the start on: a field whose
/// name comes and goes with what is written loses letters in the browser while a screen reader is on.
class Named extends StatelessWidget {
  const Named(this.name, {super.key, required this.child});
  final String name;
  final Widget child;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(label: name, child: child),
  );
}

/// The pale words in an empty field that is [Named], so that they are not read out as a second name.
class Hint extends StatelessWidget {
  const Hint(this.words, {super.key, this.lines = 1});
  final String words;

  /// As many as the field can have.
  final int lines;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(words, maxLines: lines, overflow: TextOverflow.ellipsis, style: Theme.of(context).inputDecorationTheme.hintStyle),
  );
}
