import 'package:flutter/material.dart';

import '../../models/reminder_settings.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/choice_pill.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/segmented_toggle.dart';
import '../../widgets/switch_card.dart';

class RemindersStep extends StatelessWidget {
  const RemindersStep({
    super.key,
    required this.reminders,
    required this.allowsSeveralTimes,
    required this.doseLabel,
    required this.onChanged,
  });

  final ReminderSettings reminders;
  final bool allowsSeveralTimes;
  final String doseLabel;
  final ValueChanged<ReminderSettings> onChanged;

  void _toggle(ClockTime time) =>
      onChanged(reminders.toggleTime(time, allowMultiple: allowsSeveralTimes));

  Future<void> _addCustom(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked == null) return;
    final time = ClockTime(picked.hour, picked.minute);
    if (!reminders.times.contains(time)) _toggle(time);
  }

  @override
  Widget build(BuildContext context) {
    final custom = reminders.times.where(
      (time) => !ReminderSettings.presets.contains(time),
    );
    final count = reminders.times.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        LabeledField(
          label: allowsSeveralTimes ? 'Dose times' : 'Dose time',
          helper: count > 1
              ? 'You take $doseLabel at each time, $count times a day.'
              : null,
          child: Column(
            spacing: 8,
            children: [
              Row(
                spacing: 6,
                children: [
                  for (final time in ReminderSettings.presets)
                    Expanded(child: _pill(time)),
                ],
              ),
              Row(
                spacing: 6,
                children: [
                  for (final time in custom) Expanded(child: _pill(time)),
                  Expanded(
                    child: ChoicePill(
                      label: 'Custom time',
                      icon: Icons.add_rounded,
                      selected: false,
                      onTap: () => _addCustom(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        LabeledField(
          label: 'Remind me',
          child: SegmentedToggle<LeadTime>(
            options: LeadTime.values,
            labelOf: (lead) => lead.label,
            value: reminders.lead,
            onChanged: (value) => onChanged(reminders.copyWith(lead: value)),
          ),
        ),
        SwitchCard(
          title: 'Remind me if I miss it',
          description: 'Send a follow-up after the dose window.',
          value: reminders.followUp,
          onChanged: (value) => onChanged(reminders.copyWith(followUp: value)),
        ),
        if (!allowsSeveralTimes)
          Text(
            'One dose on each dose day.',
            style: AppText.small.copyWith(color: AppColors.muted),
          ),
      ],
    );
  }

  Widget _pill(ClockTime time) => ChoicePill(
    label: time.label,
    selected: reminders.times.contains(time),
    onTap: () => _toggle(time),
  );
}
