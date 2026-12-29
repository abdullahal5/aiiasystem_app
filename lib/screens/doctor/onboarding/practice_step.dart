import 'package:flutter/material.dart';

import '../../../models/doctor/doctor_application.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/add_card.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_sheet.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/segmented_toggle.dart';
import '../../../widgets/step_flow.dart';

class PracticeStep extends StatelessWidget {
  const PracticeStep({
    super.key,
    required this.practice,
    required this.others,
    required this.onChanged,
    required this.onOthersChanged,
  });

  final Practice practice;
  final List<Practice> others;
  final ValueChanged<Practice> onChanged;
  final ValueChanged<List<Practice>> onOthersChanged;

  Future<void> _add(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final added = await showAppSheet<Practice>(
      context,
      eyebrow: 'Workplace',
      title: 'Add a location',
      builder: (_) => const _PracticeSheet(),
    );
    if (added != null) onOthersChanged([...others, added]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        PracticeForm(practice: practice, onChanged: onChanged),
        for (final other in others)
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(other.name, style: AppText.itemTitle),
                      Text(other.address, style: AppText.small),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove ${other.name}',
                  onPressed: () => onOthersChanged([
                    for (final item in others)
                      if (!identical(item, other)) item,
                  ]),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        AddCard(label: 'Add another location', onTap: () => _add(context)),
      ],
    );
  }
}

class PracticeForm extends StatelessWidget {
  const PracticeForm({
    super.key,
    required this.practice,
    required this.onChanged,
  });

  final Practice practice;
  final ValueChanged<Practice> onChanged;

  @override
  Widget build(BuildContext context) {
    final kind = practice.kind.label;
    return Column(
      spacing: 12,
      children: [
        SegmentedToggle<PracticeKind>(
          options: PracticeKind.values,
          labelOf: (kind) => kind.label,
          value: practice.kind,
          onChanged: (kind) => onChanged(practice.copyWith(kind: kind)),
        ),
        AppTextField(
          label: '$kind name',
          hint: 'Name of your ${kind.toLowerCase()}',
          initialValue: practice.name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: (value) => onChanged(practice.copyWith(name: value)),
        ),
        AppTextField(
          label: 'Department',
          hint: practice.kind == PracticeKind.clinic
              ? 'Optional'
              : 'Endocrinology',
          initialValue: practice.department,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: (value) => onChanged(practice.copyWith(department: value)),
        ),
        AppTextField(
          label: 'Address',
          hint: 'Street and city',
          initialValue: practice.address,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: (value) => onChanged(practice.copyWith(address: value)),
        ),
        AppTextField(
          label: 'Contact number',
          hint: '+1 (555) 000-0000',
          initialValue: practice.phone,
          keyboardType: TextInputType.phone,
          onChanged: (value) => onChanged(practice.copyWith(phone: value)),
        ),
      ],
    );
  }
}

class _PracticeSheet extends StatefulWidget {
  const _PracticeSheet();

  @override
  State<_PracticeSheet> createState() => _PracticeSheetState();
}

class _PracticeSheetState extends State<_PracticeSheet> {
  Practice _practice = const Practice();

  @override
  Widget build(BuildContext context) => FormSheet(
    issue: _practice.issue,
    label: 'Add location',
    onSubmit: () => Navigator.of(context).pop(_practice),
    child: PracticeForm(
      practice: _practice,
      onChanged: (value) => setState(() => _practice = value),
    ),
  );
}
