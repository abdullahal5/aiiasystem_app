import 'package:flutter/material.dart';

import '../../../models/doctor/appointment.dart';
import '../../../state/app_scope.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../widgets/choice_pill.dart';
import '../../../widgets/date_field.dart';
import '../../../widgets/labeled_field.dart';

/// Chooses a day, then one of its free times. Busy and past times are not
/// offered, so two visits can never overlap.
class SlotPicker extends StatefulWidget {
  const SlotPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.moving,
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  /// The visit being moved, when there is one.
  final Appointment? moving;

  @override
  State<SlotPicker> createState() => _SlotPickerState();
}

class _SlotPickerState extends State<SlotPicker> {
  late final _services = AppScope.of(context);
  late DateTime _day = _firstDay();

  List<DateTime> _slots(DateTime day) =>
      _services.doctor.appointments.freeSlots(day, moving: widget.moving);

  /// The visit's own day, or the first day that still has a free time.
  DateTime _firstDay() {
    final today = dateOnly(_services.now());
    var day = widget.moving == null ? today : dateOnly(widget.moving!.start);
    if (day.isBefore(today)) day = today;
    for (var i = 0; i < 30 && _slots(day).isEmpty; i++) {
      day = addDays(day, 1);
    }
    return day;
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(_services.now());
    final slots = _slots(_day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        DateField(
          label: 'Day',
          semanticLabel: 'Day of the visit',
          value: _day,
          firstDate: today,
          lastDate: addDays(today, 180),
          initialDate: _day,
          onChanged: (day) {
            setState(() => _day = dateOnly(day));
            widget.onChanged(null);
          },
        ),
        LabeledField(
          label: 'Free times',
          child: slots.isEmpty
              ? Text(
                  'No free times on this day. Choose another day.',
                  style: AppText.body,
                )
              : GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.3,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final slot in slots)
                      ChoicePill(
                        label: formatTime(slot.hour, slot.minute),
                        selected: slot == widget.value,
                        onTap: () => widget.onChanged(slot),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
