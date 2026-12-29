import 'package:flutter/material.dart';

import '../../../../models/doctor/patient_record.dart';
import '../../../../models/doctor/prescription.dart';
import '../../../../widgets/step_flow.dart';
import 'prescription_fields.dart';

class PrescribeMedicineSheet extends StatefulWidget {
  const PrescribeMedicineSheet({super.key, required this.patient});

  final PatientRecord patient;

  @override
  State<PrescribeMedicineSheet> createState() => _PrescribeMedicineSheetState();
}

class _PrescribeMedicineSheetState extends State<PrescribeMedicineSheet> {
  PrescriptionDraft _draft = const PrescriptionDraft();

  @override
  Widget build(BuildContext context) => FormSheet(
    label: 'Prescribe',
    issue: _draft.issue,
    onSubmit: () => Navigator.of(context).pop(_draft),
    child: PrescriptionFields(
      patient: widget.patient,
      draft: _draft,
      onChanged: (draft) => setState(() => _draft = draft),
    ),
  );
}
