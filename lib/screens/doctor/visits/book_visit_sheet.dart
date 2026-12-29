import 'package:flutter/material.dart';

import '../../../models/doctor/appointment.dart';
import '../../../models/doctor/patient_record.dart';
import '../../../state/app_scope.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/picker_field.dart';
import '../../../widgets/segmented_toggle.dart';
import '../../../widgets/step_flow.dart';
import 'slot_picker.dart';

class VisitDraft {
  const VisitDraft({
    this.patientId,
    this.kind = VisitKind.video,
    this.start,
    this.reason = '',
  });

  final int? patientId;
  final VisitKind kind;
  final DateTime? start;
  final String reason;

  String? get issue {
    if (patientId == null) return 'Choose a patient';
    if (start == null) return 'Choose a time';
    return null;
  }

  VisitDraft copyWith({int? patientId, VisitKind? kind, String? reason}) =>
      VisitDraft(
        patientId: patientId ?? this.patientId,
        kind: kind ?? this.kind,
        start: start,
        reason: reason ?? this.reason,
      );

  VisitDraft withStart(DateTime? start) => VisitDraft(
    patientId: patientId,
    kind: kind,
    start: start,
    reason: reason,
  );
}

class BookVisitSheet extends StatefulWidget {
  const BookVisitSheet({super.key, this.patientId});

  final int? patientId;

  @override
  State<BookVisitSheet> createState() => _BookVisitSheetState();
}

class _BookVisitSheetState extends State<BookVisitSheet> {
  late VisitDraft _draft = VisitDraft(patientId: widget.patientId);

  void _set(VisitDraft draft) => setState(() => _draft = draft);

  @override
  Widget build(BuildContext context) {
    final patients = AppScope.of(context).doctor.patients;
    return FormSheet(
      label: 'Book visit',
      issue: _draft.issue,
      onSubmit: () => Navigator.of(context).pop(_draft),
      child: Column(
        spacing: 14,
        children: [
          PickerField<PatientRecord>(
            label: 'Patient',
            options: patients.all,
            labelOf: (patient) => patient.name,
            value: switch (_draft.patientId) {
              null => null,
              final id => patients.byId(id),
            },
            onChanged: (patient) =>
                _set(_draft.copyWith(patientId: patient.id)),
          ),
          SegmentedToggle<VisitKind>(
            options: VisitKind.values,
            labelOf: (kind) => kind.label,
            value: _draft.kind,
            onChanged: (kind) => _set(_draft.copyWith(kind: kind)),
          ),
          SlotPicker(
            value: _draft.start,
            onChanged: (start) => _set(_draft.withStart(start)),
          ),
          AppTextField(
            label: 'Reason',
            hint: 'Follow-up',
            textCapitalization: TextCapitalization.sentences,
            onChanged: (reason) => _set(_draft.copyWith(reason: reason)),
          ),
        ],
      ),
    );
  }
}
