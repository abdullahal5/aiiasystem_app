import 'package:flutter/material.dart';

import '../../../../models/doctor/patient_record.dart';
import '../../../../models/doctor/prescription.dart';
import '../../../../widgets/app_text_field.dart';
import '../../../../widgets/info_banner.dart';
import '../../../../widgets/labeled_field.dart';
import '../../../../widgets/number_field.dart';
import '../../../../widgets/number_sheet.dart';
import '../../../../widgets/picker_field.dart';
import '../../../../widgets/stepper_field.dart';

/// Medicine, dose and instructions. Used wherever something is prescribed.
class PrescriptionFields extends StatelessWidget {
  const PrescriptionFields({
    super.key,
    required this.patient,
    required this.draft,
    required this.onChanged,
  });

  final PatientRecord patient;
  final PrescriptionDraft draft;
  final ValueChanged<PrescriptionDraft> onChanged;

  void _setRefills(int count) => onChanged(
    draft.copyWith(refills: count.clamp(0, PrescriptionDraft.maxRefills)),
  );

  Future<void> _editRefills(BuildContext context) async {
    final count = await showNumberSheet(
      context,
      title: 'Refills',
      unit: 'Refills',
      initial: '${draft.refills}',
      min: 0,
      max: PrescriptionDraft.maxRefills.toDouble(),
    );
    if (count != null) _setRefills(count.round());
  }

  @override
  Widget build(BuildContext context) {
    final medicine = draft.medicine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        PickerField<Medicine>(
          label: 'Medication',
          options: Medicine.catalog,
          labelOf: (medicine) => medicine.name,
          value: medicine,
          onChanged: (medicine) => onChanged(draft.withMedicine(medicine)),
        ),
        if (medicine != null)
          for (final warning in patient.warningsFor(medicine))
            InfoBanner(
              tone: BannerTone.warning,
              icon: Icons.warning_amber_rounded,
              title: 'Check before prescribing',
              message: warning,
            ),
        LabeledField(
          label: 'Dose',
          child: NumberField(
            semanticLabel: 'Dose',
            value: draft.amount,
            suffix: medicine?.unit.label,
            onChanged: (amount) => onChanged(draft.withAmount(amount)),
          ),
        ),
        PickerField<MedicineFrequency>(
          label: 'Frequency',
          options: MedicineFrequency.values,
          labelOf: (value) => value.label,
          value: draft.frequency,
          onChanged: (value) => onChanged(draft.copyWith(frequency: value)),
        ),
        PickerField<MedicineRoute>(
          label: 'Route',
          // Only ways this medicine is actually given.
          options: medicine?.routes ?? MedicineRoute.values,
          labelOf: (value) => value.label,
          value: draft.route,
          onChanged: (value) => onChanged(draft.copyWith(route: value)),
        ),
        StepperField(
          label: 'Refills',
          value: '${draft.refills}',
          onStep: (step) => _setRefills(draft.refills + step),
          onEdit: () => _editRefills(context),
        ),
        AppTextField(
          // Rebuilt while the text still follows the fields above.
          key: ValueKey(
            draft.customInstructions == null ? draft.instructions : 'custom',
          ),
          label: 'Instructions',
          hint: 'Written for you once the fields above are set',
          initialValue: draft.instructions,
          lines: 2,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (text) =>
              onChanged(draft.copyWith(customInstructions: text)),
        ),
      ],
    );
  }
}
