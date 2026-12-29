import 'package:flutter/material.dart';

import '../../../../models/doctor/prescription.dart';
import '../../../../models/dose.dart';
import '../../../../theme/app_text.dart';
import '../../../../widgets/labeled_field.dart';
import '../../../../widgets/number_field.dart';
import '../../../../widgets/step_flow.dart';
import '../../../../widgets/summary_row.dart';

class ChangeDoseSheet extends StatefulWidget {
  const ChangeDoseSheet({super.key, required this.prescription});

  final Prescription prescription;

  @override
  State<ChangeDoseSheet> createState() => _ChangeDoseSheetState();
}

class _ChangeDoseSheetState extends State<ChangeDoseSheet> {
  double? _amount;

  String? get _issue =>
      Prescription.amountIssue(_amount) ??
      (_amount == widget.prescription.dose.amount
          ? 'This is already the current dose'
          : null);

  @override
  Widget build(BuildContext context) {
    final item = widget.prescription;
    final unit = item.medicine.unit;
    return FormSheet(
      label: 'Save new dose',
      issue: _issue,
      onSubmit: () => Navigator.of(context).pop(_amount),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          SummaryRow(label: 'Current dose', value: item.dose.label),
          LabeledField(
            label: 'New dose',
            child: NumberField(
              semanticLabel: 'New dose',
              value: _amount,
              suffix: unit.label,
              onChanged: (value) => setState(() => _amount = value),
            ),
          ),
          if (_issue == null)
            Text(
              'New instructions: '
              '${instructionsFor(item.route, Dose(_amount!, unit), item.frequency)}',
              style: AppText.body,
            ),
        ],
      ),
    );
  }
}
