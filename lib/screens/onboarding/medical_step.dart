import 'package:flutter/material.dart';

import '../../models/medical_history.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_card.dart';
import '../../widgets/check_card.dart';
import '../../widgets/dashed_border.dart';
import '../../widgets/removable_chip.dart';
import '../../widgets/section_card.dart';
import '../../widgets/tag_search_field.dart';
import 'medication_sheet.dart';

class MedicalStep extends StatelessWidget {
  const MedicalStep({
    super.key,
    required this.history,
    required this.onChanged,
  });

  final MedicalHistory history;
  final ValueChanged<MedicalHistory> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 18,
      children: [
        _Allergies(history: history, onChanged: onChanged),
        _Medications(history: history, onChanged: onChanged),
        _Conditions(history: history, onChanged: onChanged),
      ],
    );
  }
}

class _Allergies extends StatelessWidget {
  const _Allergies({required this.history, required this.onChanged});

  final MedicalHistory history;
  final ValueChanged<MedicalHistory> onChanged;

  static const _common = [
    'Penicillin',
    'Sulfa Drugs',
    'Aspirin',
    'Ibuprofen',
    'Codeine',
    'Latex',
    'Peanuts',
    'Tree Nuts',
    'Shellfish',
    'Fish',
    'Eggs',
    'Milk',
    'Soy',
    'Wheat',
    'Sesame',
  ];

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.emergency_rounded,
      title: 'Known Drug & Food Allergies',
      children: [
        TagSearchField(
          hint: 'Search allergy',
          suggestions: _common,
          isAdded: history.hasAllergy,
          onAdd: (name) => onChanged(history.addAllergy(name)),
        ),
        if (history.allergies.isNotEmpty)
          Wrap(
            spacing: 8,
            children: [
              for (final allergy in history.allergies)
                RemovableChip(
                  label: allergy,
                  onRemove: () => onChanged(history.removeAllergy(allergy)),
                ),
            ],
          ),
        CheckCard(
          checked: history.noAllergies,
          onChanged: (value) => onChanged(history.withNoAllergies(value)),
          child: Text.rich(
            TextSpan(
              text: 'I have ',
              children: [
                TextSpan(
                  text: 'No Known Allergies',
                  style: AppText.smallStrong,
                ),
                const TextSpan(text: ' (food, peptide, or pharmaceuticals)'),
              ],
            ),
            style: AppText.small,
          ),
        ),
      ],
    );
  }
}

class _Medications extends StatelessWidget {
  const _Medications({required this.history, required this.onChanged});

  final MedicalHistory history;
  final ValueChanged<MedicalHistory> onChanged;

  Future<void> _add(BuildContext context) async {
    final medication = (await showMedicationSheet(context))?.medication;
    if (medication != null) onChanged(history.addMedication(medication));
  }

  Future<void> _edit(BuildContext context, int index) async {
    final edit = await showMedicationSheet(
      context,
      existing: history.medications[index],
    );
    if (edit == null) return;
    final medication = edit.medication;
    onChanged(
      medication == null
          ? history.removeMedication(index)
          : history.replaceMedication(index, medication),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.medication_liquid_outlined,
      title: 'Current Medications & Supplements',
      children: [
        for (final (index, medication) in history.medications.indexed)
          AppCard(
            padding: const EdgeInsets.all(14),
            onTap: () => _edit(context, index),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(medication.name, style: AppText.itemTitle),
                      if (medication.summary.isNotEmpty)
                        Text(medication.summary, style: AppText.small),
                    ],
                  ),
                ),
                const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: AppColors.ink,
                  semanticLabel: 'Edit',
                ),
              ],
            ),
          ),
        DashedBorder(
          color: AppColors.mintBorder,
          radius: 12,
          child: TextButton.icon(
            onPressed: () => _add(context),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
            label: Text(
              'Add Medication or Supplement',
              style: AppText.smallStrong,
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: AppColors.mintSurface,
              minimumSize: const Size.fromHeight(46),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Conditions extends StatelessWidget {
  const _Conditions({required this.history, required this.onChanged});

  final MedicalHistory history;
  final ValueChanged<MedicalHistory> onChanged;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.assignment_ind_outlined,
      title: 'Pre-Existing Health Conditions',
      children: [
        for (final condition in HealthCondition.values)
          CheckCard(
            checked: history.conditions.contains(condition),
            onChanged: (_) => onChanged(history.toggleCondition(condition)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(condition.title, style: AppText.itemTitle),
                const SizedBox(height: 2),
                Text(condition.detail, style: AppText.small),
              ],
            ),
          ),
        CheckCard(
          checked: history.noConditions,
          onChanged: (value) => onChanged(history.withNoConditions(value)),
          child: Text(
            'None of the above pre-existing conditions',
            style: AppText.itemTitle,
          ),
        ),
      ],
    );
  }
}
