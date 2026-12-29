import 'package:flutter/material.dart';

import '../../../../models/doctor/patient_record.dart';
import '../../../../models/doctor/prescription.dart';
import '../../../../state/app_scope.dart';
import '../../../../utils/dates.dart';
import '../../../../widgets/app_text_field.dart';
import '../../../../widgets/date_field.dart';
import '../../../../widgets/labeled_field.dart';
import '../../../../widgets/picker_field.dart';
import '../../../../widgets/step_flow.dart';
import 'prescription_fields.dart';

typedef ProtocolPrescription = ({
  CarePlanDraft plan,
  PrescriptionDraft medicine,
});

/// A plan together with the medication it starts with.
class PrescribeProtocolSheet extends StatefulWidget {
  const PrescribeProtocolSheet({super.key, required this.patient});

  final PatientRecord patient;

  @override
  State<PrescribeProtocolSheet> createState() => _PrescribeProtocolSheetState();
}

class _PrescribeProtocolSheetState extends State<PrescribeProtocolSheet> {
  late final _today = dateOnly(AppScope.of(context).now());
  late CarePlanDraft _plan = CarePlanDraft(
    start: _today,
    end: addDays(_today, 84),
  );
  PrescriptionDraft _medicine = const PrescriptionDraft();

  void _setPlan(CarePlanDraft plan) => setState(() => _plan = plan);

  @override
  Widget build(BuildContext context) {
    return FormSheet(
      label: 'Prescribe',
      issue: _plan.issue ?? _medicine.issue,
      onSubmit: () =>
          Navigator.of(context).pop((plan: _plan, medicine: _medicine)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          AppTextField(
            label: 'Plan title',
            hint: 'Weight and glucose plan',
            textCapitalization: TextCapitalization.sentences,
            onChanged: (title) => _setPlan(_plan.copyWith(title: title)),
          ),
          PickerField<String>(
            label: 'Protocol',
            options: CarePlan.protocols,
            labelOf: (value) => value,
            value: _plan.protocol,
            onChanged: (value) => _setPlan(_plan.copyWith(protocol: value)),
          ),
          AppTextField(
            label: 'Clinical goal',
            hint: 'HbA1c below 7.0%',
            textCapitalization: TextCapitalization.sentences,
            onChanged: (goal) => _setPlan(_plan.copyWith(goal: goal)),
          ),
          DateField(
            label: 'Start date',
            semanticLabel: 'Start date',
            value: _plan.start,
            firstDate: _today,
            lastDate: addDays(_today, 365),
            initialDate: _today,
            onChanged: (date) => _setPlan(_plan.copyWith(start: date)),
          ),
          DateField(
            label: 'End date',
            semanticLabel: 'End date',
            value: _plan.end,
            firstDate: _today,
            lastDate: addDays(_today, 365 * 3),
            initialDate: _today,
            onChanged: (date) => _setPlan(_plan.copyWith(end: date)),
          ),
          const SizedBox(height: 4),
          const GroupTitle('Initial medication'),
          PrescriptionFields(
            patient: widget.patient,
            draft: _medicine,
            onChanged: (draft) => setState(() => _medicine = draft),
          ),
        ],
      ),
    );
  }
}
