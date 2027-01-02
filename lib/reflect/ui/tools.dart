import 'package:material_ui/material_ui.dart';

import '../../app/press.dart';
import '../../theme/sky.dart';
import 'parchment.dart';

enum Tool {
  words('Text pen', Icons.edit_note_rounded),
  ink('Ink pen', Icons.draw_rounded),
  eraser('Eraser', Icons.auto_fix_normal_rounded);

  const Tool(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// A small round button on the paper.
class _ToolButton extends StatelessWidget {
  const _ToolButton({super.key, required this.label, required this.child, required this.onTap, this.on = false});
  final String label;
  final Widget child;
  final VoidCallback? onTap;
  final bool on;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Semantics(
      button: true,
      selected: on,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: on ? paperInk : Colors.transparent,
        shape: const CircleBorder(),
        child: Press(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(dimension: 48, child: Center(child: child)),
        ),
      ),
    ),
  );
}

/// Everything one can write, draw and undo with.
class ToolTray extends StatelessWidget {
  const ToolTray({
    super.key,
    required this.tool,
    required this.onTool,
    required this.colour,
    required this.onColour,
    required this.width,
    required this.onWidth,
    required this.finger,
    required this.onFinger,
    required this.onUndo,
    required this.onRedo,
    required this.onEmoji,
    required this.onDelete,
  });
  final Tool tool;
  final ValueChanged<Tool> onTool;
  final int colour;
  final ValueChanged<int> onColour;
  final double width;
  final ValueChanged<double> onWidth;

  /// Whether a finger draws. Null when there is nothing to choose, because no stylus was ever used.
  final bool? finger;
  final ValueChanged<bool> onFinger;
  final VoidCallback? onUndo, onRedo;
  final VoidCallback onEmoji, onDelete;

  @override
  Widget build(BuildContext context) {
    Widget icon(IconData i, {bool on = false, bool faint = false}) =>
        Icon(i, size: 27, color: on ? paperLight : (faint ? paperInk.withValues(alpha: .3) : paperInk));
    Widget button(String name, String label, IconData i, VoidCallback? onTap, {bool on = false}) => _ToolButton(
      key: ValueKey('tool-$name'),
      label: label,
      on: on,
      onTap: onTap,
      child: icon(i, on: on, faint: onTap == null),
    );
    // The three tools have their names on them, because their pictures look alike.
    Widget named(Tool t) {
      final on = t == tool;
      return Semantics(
        button: true,
        selected: on,
        label: t.label,
        excludeSemantics: true,
        onTap: () => onTool(t),
        child: Material(
          color: on ? paperInk : Colors.transparent,
          shape: const StadiumBorder(),
          child: Press(
            key: ValueKey('tool-${t.name}'),
            customBorder: const StadiumBorder(),
            onTap: () => onTool(t),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(t.icon, size: 24, color: on ? paperLight : paperInk),
                  const SizedBox(width: 6),
                  Text(t.label, style: anek(16, weight: 650, color: on ? paperLight : paperInk)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: paperLight,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
        side: const BorderSide(color: Color(0xFF8A5A2E), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Wrap(
          alignment: WrapAlignment.end,
          spacing: 2,
          runSpacing: 2,
          children: [
            if (tool == Tool.ink) ...[
              for (final (i, c) in inkColours.indexed)
                _ToolButton(
                  key: ValueKey('ink-$i'),
                  label: '${inkNames[i]} ink',
                  onTap: () => onColour(i),
                  child: Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: i == colour ? paperInk : Colors.transparent, width: 2.5),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: c),
                    ),
                  ),
                ),
              for (final MapEntry(key: w, value: name) in inkWidths.entries)
                _ToolButton(
                  key: ValueKey('width-$name'),
                  label: '$name line',
                  on: w == width,
                  onTap: () => onWidth(w),
                  child: Container(
                    width: 26,
                    height: w * 1.6,
                    decoration: BoxDecoration(color: w == width ? paperLight : paperInk, borderRadius: BorderRadius.circular(6)),
                  ),
                ),
            ],
            if (tool != Tool.words)
              if (finger case final finger?)
                button(
                  'finger',
                  finger ? 'Finger draws' : 'Use finger to draw',
                  Icons.touch_app_rounded,
                  () => onFinger(!finger),
                  on: finger,
                ),
            for (final t in Tool.values) named(t),
            // Together on one line, so none of them is left over alone.
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                button('undo', 'Undo', Icons.undo_rounded, onUndo),
                button('redo', 'Redo', Icons.redo_rounded, onRedo),
                button('emoji', 'Emoji in the text', Icons.emoji_emotions_outlined, onEmoji),
                button('delete', 'Delete this reflection', Icons.delete_outline_rounded, onDelete),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
