import 'package:flutter/material.dart';

import '../../../models/doctor/appointment.dart';
import '../../../widgets/step_flow.dart';
import 'slot_picker.dart';

class RescheduleSheet extends StatefulWidget {
  const RescheduleSheet({super.key, required this.visit});

  final Appointment visit;

  @override
  State<RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<RescheduleSheet> {
  DateTime? _start;

  @override
  Widget build(BuildContext context) => FormSheet(
    label: 'Move visit',
    issue: _start == null ? 'Choose a new time' : null,
    onSubmit: () => Navigator.of(context).pop(_start),
    child: SlotPicker(
      value: _start,
      moving: widget.visit,
      onChanged: (value) => setState(() => _start = value),
    ),
  );
}
