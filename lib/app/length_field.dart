import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/day_time.dart';
import '../theme/sky.dart';
import 'pen.dart';

/// A length of time in minutes, to type, to write by hand, or to change in steps of five.
class LengthField extends StatefulWidget {
  const LengthField({
    super.key,
    required this.label,
    this.help,
    required this.value,
    required this.onChanged,
    this.from = 0,
    this.last = false,
  });
  final String label;
  final String? help;
  final int? value;

  /// Null when the field is empty or cannot be read.
  final ValueChanged<int?> onChanged;

  /// Where the steps begin while the field is empty.
  final int from;

  /// Whether nothing is left to fill in after it.
  final bool last;

  @override
  State<LengthField> createState() => _LengthFieldState();
}

class _LengthFieldState extends State<LengthField> {
  late final _text = TextEditingController(text: widget.value?.toString() ?? '');
  late final _focus = FocusNode()..addListener(_leave);
  bool _wrong = false;

  @override
  void didUpdateWidget(LengthField old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value && !_focus.hasFocus && !_wrong) _text.text = widget.value?.toString() ?? '';
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// "1:30" becomes "90" once the field is left.
  void _leave() {
    if (!_focus.hasFocus && _read(_text.text) != null) _text.text = '${_read(_text.text)}';
  }

  static int? _read(String text) => switch (parseLength(text)) {
    final m? when m >= 1 && m <= minutesInDay => m,
    _ => null,
  };

  void _typed(String text) {
    final minutes = _read(text);
    setState(() => _wrong = minutes == null && text.trim().isNotEmpty);
    widget.onChanged(minutes);
  }

  void _step(int by) {
    final now = widget.value ?? widget.from;
    // To the next multiple of five, not five further.
    final next = (by > 0 ? (now ~/ 5 + 1) * 5 : ((now - 1) ~/ 5) * 5).clamp(widget.value == null ? 5 : 1, minutesInDay);
    _text.value = TextEditingValue(
      text: '$next',
      selection: TextSelection.collapsed(offset: '$next'.length),
    );
    _typed('$next');
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), large = MediaQuery.textScalerOf(context).scale(16) > 21, value = widget.value;
    final below = [?widget.help, if (value != null && value >= 60) lengthLabel(value)].join(', ');
    Widget step(IconData icon, String what, int by) => IconButton.outlined(
      onPressed: () => _step(by),
      icon: Icon(icon, size: 24, color: s.ink),
      tooltip: '${widget.label}: $what',
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        side: BorderSide(color: s.soft, width: 2),
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: anek(19, weight: 650, color: s.ink)),
        if (below.isNotEmpty) Text(below, style: anek(16, color: s.soft)),
      ],
    );
    final field = TextField(
      stylusHandwritingEnabled: false, // PenWriting does this
      key: ValueKey('length-${widget.label}'),
      controller: _text,
      focusNode: _focus,
      keyboardType: const NumberOrPen(),
      inputFormatters: [LengthLimitingTextInputFormatter(20)],
      selectAllOnFocus: true,
      textAlign: TextAlign.center,
      textInputAction: widget.last ? TextInputAction.done : TextInputAction.next,
      style: anek(21, weight: 650, color: s.ink),
      decoration: InputDecoration(
        hintText: 'min',
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        semanticCounterText: '',
        // Read out with the field, as its name stands beside it.
        label: Semantics(label: '${widget.label}, minutes', child: const SizedBox()),
        floatingLabelBehavior: FloatingLabelBehavior.never,
      ),
      onChanged: _typed,
    );
    final row = Row(
      children: [
        if (!large) Expanded(child: words),
        step(Icons.remove_rounded, '5 minutes less', -1),
        const SizedBox(width: 6),
        if (large) Expanded(child: field) else SizedBox(width: 104, child: field),
        const SizedBox(width: 6),
        step(Icons.add_rounded, '5 minutes more', 1),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (large) ...[words, const SizedBox(height: 6)],
          row,
          if (_wrong)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Write minutes, such as 45, or 1:30 for an hour and a half.',
                style: anek(17, weight: 600, color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}
