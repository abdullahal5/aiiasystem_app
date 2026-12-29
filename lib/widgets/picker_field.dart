import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'field_card.dart';
import 'option_sheet.dart';

/// Field that opens a list of options instead of the keyboard.
class PickerField<T> extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.options,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.initial,
    this.compact = false,
  });

  final String label;
  final List<T> options;
  final String Function(T) labelOf;
  final T? value;
  final ValueChanged<T> onChanged;
  final T? initial;

  /// Smaller text and padding, for several fields in one row.
  final bool compact;

  Future<void> _open(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final picked = await showOptionSheet<T>(
      context,
      title: label,
      options: options,
      labelOf: labelOf,
      selected: value,
      initial: initial,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final current = value;
    final text = current == null ? 'Select' : labelOf(current);
    final style = compact ? AppText.fieldValueSmall : AppText.fieldValue;
    return Semantics(
      button: true,
      label: '$label, $text',
      excludeSemantics: true,
      onTap: () => _open(context),
      child: FieldCard(
        label: label,
        onTap: () => _open(context),
        padding: compact
            ? const EdgeInsets.fromLTRB(12, 13, 8, 13)
            : const EdgeInsets.fromLTRB(16, 15, 16, 15),
        trailing: compact
            ? null
            : const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.muted,
              ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            text,
            style: current == null
                ? style.copyWith(color: AppColors.muted)
                : style,
          ),
        ),
      ),
    );
  }
}
