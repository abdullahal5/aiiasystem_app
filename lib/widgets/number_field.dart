import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/numbers.dart';
import 'app_card.dart';

/// Decimal input that reports null while the text is not a number.
class NumberField extends StatefulWidget {
  const NumberField({
    super.key,
    required this.semanticLabel,
    required this.value,
    required this.onChanged,
    this.hint = '0',
    this.suffix,
    this.trailing,
    this.compact = false,
    this.enabled = true,
  });

  final String semanticLabel;
  final double? value;
  final ValueChanged<double?> onChanged;
  final String hint;

  /// Unit shown after the number.
  final String? suffix;

  /// Control shown after the number, such as a unit switch.
  final Widget? trailing;
  final bool compact;
  final bool enabled;

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  late final _text = TextEditingController(text: _format(widget.value));

  static String _format(double? value) =>
      value == null ? '' : formatNumber(value, decimals: 3);

  @override
  void didUpdateWidget(NumberField old) {
    super.didUpdateWidget(old);
    // Follow changes from outside, but never rewrite what is being typed.
    if (widget.value != old.value && widget.value != parseNumber(_text.text)) {
      _text.text = _format(widget.value);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.compact ? AppText.fieldValueSmall : AppText.fieldValue;
    return AppCard(
      radius: widget.compact ? 10 : 16,
      padding: EdgeInsets.fromLTRB(
        widget.compact ? 10 : 16,
        0,
        widget.trailing == null ? (widget.compact ? 6 : 16) : 5,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: widget.semanticLabel,
              child: TextField(
                controller: _text,
                enabled: widget.enabled,
                onChanged: (text) => widget.onChanged(parseNumber(text)),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                style: style,
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: style.copyWith(color: AppColors.hint),
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: widget.compact ? 11 : 17,
                  ),
                ),
              ),
            ),
          ),
          if (widget.suffix case final suffix?)
            Text(
              suffix,
              style: AppText.fieldValueSmall.copyWith(color: AppColors.body),
            ),
          ?widget.trailing,
        ],
      ),
    );
  }
}
