import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../money/rules/money.dart';
import '../theme/sky.dart';
import 'pen.dart';

/// An amount in rupees, to type or to write by hand: "1250.50", "2k", "1.5 lakh".
class AmountField extends StatefulWidget {
  const AmountField({
    super.key,
    required this.name,
    required this.label,
    required this.value,
    required this.onChanged,
    this.big = false,
    this.last = false,
  });

  /// The key of the field itself.
  final String name, label;

  /// In paise.
  final int? value;

  /// The amount, and whether something is written that is no amount.
  final void Function(int? value, bool wrong) onChanged;

  /// The amount is what matters most on this form.
  final bool big;

  /// Whether nothing is left to fill in after it.
  final bool last;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  late final _text = TextEditingController(text: _written(widget.value));
  late final _focus = FocusNode()..addListener(_leave);
  bool _wrong = false;

  static String _written(int? value) => value == null ? '' : rupees(value).replaceFirst('₹', '');

  @override
  void didUpdateWidget(AmountField old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value && widget.value != parseRupees(_text.text)) {
      _text.text = _written(widget.value);
      _wrong = false;
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// "1.5 lakh" becomes "1,50,000" once the field is left.
  void _leave() {
    final value = parseRupees(_text.text);
    if (!_focus.hasFocus && value != null) _text.text = _written(value);
  }

  void _typed(String text) {
    final value = parseRupees(text);
    setState(() => _wrong = value == null && text.trim().isNotEmpty);
    widget.onChanged(value, _wrong);
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), style = anek(widget.big ? 38 : 21, weight: widget.big ? 750 : 650, color: s.ink, height: 1.15);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          stylusHandwritingEnabled: false, // PenWriting does this
          key: ValueKey(widget.name),
          controller: _text,
          focusNode: _focus,
          keyboardType: const NumberOrPen(decimal: true),
          inputFormatters: [LengthLimitingTextInputFormatter(24)],
          selectAllOnFocus: true,
          textInputAction: widget.last ? TextInputAction.done : TextInputAction.next,
          style: style,
          decoration: InputDecoration(
            labelText: widget.label,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            prefixText: '₹ ',
            prefixStyle: style.copyWith(color: s.soft),
          ),
          onChanged: _typed,
        ),
        if (_wrong)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Write an amount, such as 250 or 1,250.50.',
              style: anek(17, weight: 600, color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
