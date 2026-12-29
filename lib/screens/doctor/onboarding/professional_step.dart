import 'package:flutter/material.dart';

import '../../../models/doctor/doctor_application.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/date_field.dart';
import '../../../widgets/number_sheet.dart';
import '../../../widgets/picker_field.dart';
import '../../../widgets/stepper_field.dart';

class ProfessionalStep extends StatelessWidget {
  const ProfessionalStep({
    super.key,
    required this.info,
    required this.today,
    required this.onChanged,
  });

  final ProfessionalInfo info;
  final DateTime today;
  final ValueChanged<ProfessionalInfo> onChanged;

  static const _maxYears = 60;

  Future<void> _editYears(BuildContext context) async {
    final years = await showNumberSheet(
      context,
      title: 'Years of experience',
      unit: 'Years',
      initial: '${info.years}',
      min: 0,
      max: _maxYears.toDouble(),
    );
    if (years != null) onChanged(info.copyWith(years: years.round()));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        AppTextField(
          label: 'Full name',
          hint: 'As shown on your license',
          initialValue: info.name,
          textCapitalization: TextCapitalization.words,
          onChanged: (name) => onChanged(info.copyWith(name: name)),
        ),
        DateField(
          label: 'Date of birth',
          semanticLabel: 'Date of birth',
          value: info.birthDate,
          firstDate: DateTime(today.year - 90),
          lastDate: today,
          initialDate: DateTime(today.year - 40),
          onChanged: (date) => onChanged(info.copyWith(birthDate: date)),
        ),
        PickerField<Specialty>(
          label: 'Medical specialization',
          options: Specialty.values,
          labelOf: (value) => value.label,
          value: info.specialty,
          onChanged: (value) => onChanged(info.copyWith(specialty: value)),
        ),
        StepperField(
          label: 'Experience',
          value: '${info.years}',
          unit: info.years == 1 ? 'year' : 'years',
          onStep: (step) => onChanged(
            info.copyWith(years: (info.years + step).clamp(0, _maxYears)),
          ),
          onEdit: () => _editYears(context),
        ),
        PickerField<MedicalDegree>(
          label: 'Medical degree',
          options: MedicalDegree.values,
          labelOf: (value) => value.label,
          value: info.degree,
          onChanged: (value) => onChanged(info.copyWith(degree: value)),
        ),
        AppTextField(
          label: 'Additional degree / fellowship',
          hint: 'Optional',
          initialValue: info.additional,
          textCapitalization: TextCapitalization.words,
          onChanged: (value) => onChanged(info.copyWith(additional: value)),
        ),
      ],
    );
  }
}
