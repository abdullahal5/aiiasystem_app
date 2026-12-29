import 'package:flutter/material.dart';

import '../../models/dose_schedule.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/dates.dart';
import '../../widgets/app_card.dart';
import '../../widgets/choice_pill.dart';
import '../../widgets/date_field.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/number_field.dart';
import '../../widgets/picker_field.dart';
import '../../widgets/segmented_toggle.dart';

class ScheduleStep extends StatelessWidget {
  const ScheduleStep({
    super.key,
    required this.today,
    required this.schedule,
    required this.onChanged,
  });

  final DateTime today;
  final DoseSchedule schedule;
  final ValueChanged<DoseSchedule> onChanged;

  @override
  Widget build(BuildContext context) {
    final start = schedule.start;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        LabeledField(
          label: 'Frequency',
          child: SegmentedToggle<Frequency>(
            options: Frequency.values,
            labelOf: (frequency) => frequency.label,
            value: schedule.frequency,
            onChanged: (value) => onChanged(schedule.withFrequency(value)),
          ),
        ),
        if (schedule.frequency == Frequency.custom)
          LabeledField(
            label: 'Dose days',
            child: Row(
              spacing: 5,
              children: [
                for (var day = 1; day <= 7; day++)
                  Expanded(
                    child: ChoicePill(
                      label: weekdayShort(day),
                      selected: schedule.weekdays.contains(day),
                      onTap: () => onChanged(schedule.toggleWeekday(day)),
                    ),
                  ),
              ],
            ),
          ),
        LabeledField(
          label: 'Start date',
          child: DateField(
            semanticLabel: 'Start date',
            value: start,
            firstDate: today,
            lastDate: addDays(today, 365),
            initialDate: today,
            onChanged: (value) => onChanged(schedule.withStart(value)),
          ),
        ),
        if (schedule.frequency == Frequency.weekly && start != null)
          _PreferredDay(weekday: start.weekday),
        LabeledField(
          label: 'How long',
          child: SegmentedToggle<DurationMode>(
            options: schedule.availableModes,
            labelOf: (mode) => mode.label,
            value: schedule.mode,
            onChanged: (value) => onChanged(schedule.withMode(value)),
          ),
        ),
        switch (schedule.mode) {
          DurationMode.endDate => LabeledField(
            label: 'End date (optional)',
            helper: 'Leave empty to continue until you stop it.',
            child: DateField(
              semanticLabel: 'End date',
              value: schedule.endDate,
              placeholder: 'No end date',
              firstDate: start ?? today,
              lastDate: addDays(start ?? today, 365 * 3),
              initialDate: addDays(start ?? today, 12 * 7),
              onChanged: (value) => onChanged(schedule.withEndDate(value)),
              onCleared: () => onChanged(schedule.withEndDate(null)),
            ),
          ),
          DurationMode.weeks => LabeledField(
            label: 'Number of weeks',
            child: NumberField(
              semanticLabel: 'Number of weeks',
              value: schedule.weeks?.toDouble(),
              hint: '12',
              suffix: 'weeks',
              onChanged: (value) =>
                  onChanged(schedule.withWeeks(value?.floor())),
            ),
          ),
          DurationMode.cycle => PickerField<DosingCycle>(
            label: 'Peptide cycle',
            options: DosingCycle.values,
            labelOf: (cycle) => cycle.label,
            value: schedule.cycle,
            onChanged: (value) => onChanged(schedule.withCycle(value)),
          ),
        },
      ],
    );
  }
}

class _PreferredDay extends StatelessWidget {
  const _PreferredDay({required this.weekday});

  final int weekday;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      selected: true,
      padding: const EdgeInsets.all(14),
      child: Row(
        spacing: 12,
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            size: 18,
            color: AppColors.primary,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dose day', style: AppText.small),
                Text(weekdayName(weekday), style: AppText.fieldValueSmall),
              ],
            ),
          ),
          Flexible(
            child: Text(
              'Follows start date',
              textAlign: TextAlign.end,
              style: AppText.small.copyWith(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}
