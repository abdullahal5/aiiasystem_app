import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/dates.dart';
import 'app_card.dart';

/// Opens the system-style calendar.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.semanticLabel,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.initialDate,
    required this.onChanged,
    this.onCleared,
    this.placeholder = 'Select a date',
    this.label,
  });

  final String semanticLabel;
  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Where the calendar opens while nothing is chosen.
  final DateTime initialDate;
  final ValueChanged<DateTime> onChanged;

  /// Makes the date optional by showing a clear button.
  final VoidCallback? onCleared;
  final String placeholder;

  /// Shows the name inside the card, like the text fields.
  final String? label;

  Future<void> _pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    var initial = value ?? initialDate;
    if (initial.isBefore(firstDate)) initial = firstDate;
    if (initial.isAfter(lastDate)) initial = lastDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final date = value;
    final text = date == null ? placeholder : formatDate(date);
    return Semantics(
      button: true,
      label: semanticLabel,
      child: AppCard(
        onTap: () => _pick(context),
        padding: EdgeInsets.fromLTRB(
          16,
          label == null ? 4 : 11,
          4,
          label == null ? 4 : 7,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  if (label case final label?)
                    ExcludeSemantics(
                      child: Text(
                        label.toUpperCase(),
                        style: AppText.fieldLabelStrong,
                      ),
                    ),
                  Text(
                    text,
                    style: date == null
                        ? AppText.fieldInput.copyWith(color: AppColors.muted)
                        : AppText.fieldValueSmall,
                  ),
                ],
              ),
            ),
            if (date != null && onCleared != null)
              IconButton(
                onPressed: onCleared,
                tooltip: 'Clear $semanticLabel',
                icon: const Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: AppColors.muted,
                ),
              )
            else
              const SizedBox.square(
                dimension: 48,
                child: Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
