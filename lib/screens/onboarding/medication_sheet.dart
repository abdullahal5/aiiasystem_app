import 'package:flutter/material.dart';

import '../../models/medical_history.dart';
import '../../state/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../tour/tour_samples.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_link.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/app_text_field.dart';

/// Result of the sheet. A null [medication] means it should be removed.
typedef MedicationEdit = ({Medication? medication});

/// Returns null when dismissed without saving.
Future<MedicationEdit?> showMedicationSheet(
  BuildContext context, {
  Medication? existing,
}) {
  return showAppSheet<MedicationEdit>(
    context,
    title: existing == null ? 'Add medication' : 'Edit medication',
    builder: (_) => _MedicationForm(existing: existing),
  );
}

class _MedicationForm extends StatefulWidget {
  const _MedicationForm({required this.existing});

  final Medication? existing;

  @override
  State<_MedicationForm> createState() => _MedicationFormState();
}

class _MedicationFormState extends State<_MedicationForm> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _dose = TextEditingController(text: widget.existing?.dose);
  late final _schedule = TextEditingController(text: widget.existing?.schedule);

  @override
  void dispose() {
    _name.dispose();
    _dose.dispose();
    _schedule.dispose();
    super.dispose();
  }

  void _close(Medication? medication) =>
      Navigator.of(context).pop((medication: medication));

  void _save() => _close(
    _name.text.trim().isEmpty
        ? TourSamples.medication
        : Medication(
            name: _name.text.trim(),
            dose: _dose.text.trim(),
            schedule: _schedule.text.trim(),
          ),
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        children: [
          AppTextField(
            label: 'Name',
            hint: 'e.g. Metformin',
            controller: _name,
            autofocus: widget.existing == null,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 10),
          AppTextField(
            label: 'Dose (optional)',
            hint: 'e.g. 500mg',
            controller: _dose,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 10),
          AppTextField(
            label: 'How you take it (optional)',
            hint: 'e.g. Oral, daily with dinner',
            controller: _schedule,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder(
            valueListenable: _name,
            builder: (_, name, _) => AppButton(
              label: 'Save',
              showArrow: false,
              onPressed:
                  name.text.trim().isEmpty && !AppScope.of(context).tourMode
                  ? null
                  : _save,
            ),
          ),
          if (widget.existing != null)
            AppLink(
              label: 'Remove medication',
              style: AppText.link.copyWith(color: AppColors.danger),
              onTap: () => _close(null),
            ),
        ],
      ),
    );
  }
}
