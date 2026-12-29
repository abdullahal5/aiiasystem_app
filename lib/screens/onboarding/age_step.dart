import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../models/birth_date.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/dates.dart';
import '../../widgets/app_link.dart';
import '../../widgets/app_message.dart';
import '../../widgets/check_card.dart';
import '../../widgets/picker_field.dart';

class AgeStep extends StatelessWidget {
  const AgeStep({
    super.key,
    required this.today,
    required this.birthDate,
    required this.onBirthDateChanged,
    required this.accepted,
    required this.onAcceptedChanged,
  });

  final DateTime today;
  final BirthDate birthDate;
  final ValueChanged<BirthDate> onBirthDateChanged;
  final bool accepted;
  final ValueChanged<bool> onAcceptedChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date of birth',
          style: AppText.smallStrong.copyWith(color: AppColors.ink),
        ),
        const SizedBox(height: 8),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: PickerField<int>(
                label: 'Month',
                compact: true,
                options: [for (var m = 1; m <= 12; m++) m],
                labelOf: monthName,
                value: birthDate.month,
                onChanged: (m) =>
                    onBirthDateChanged(birthDate.copyWith(month: m)),
              ),
            ),
            Expanded(
              child: PickerField<int>(
                label: 'Day',
                compact: true,
                options: [for (var d = 1; d <= birthDate.daysInMonth; d++) d],
                labelOf: (d) => '$d',
                value: birthDate.day,
                onChanged: (d) =>
                    onBirthDateChanged(birthDate.copyWith(day: d)),
              ),
            ),
            Expanded(
              child: PickerField<int>(
                label: 'Year',
                compact: true,
                options: [for (var i = 0; i <= 110; i++) today.year - i],
                labelOf: (y) => '$y',
                value: birthDate.year,
                initial: today.year - 35,
                onChanged: (y) =>
                    onBirthDateChanged(birthDate.copyWith(year: y)),
              ),
            ),
          ],
        ),
        if (birthDate.isUnderage(today)) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              'You must be ${BirthDate.minimumAge} or older to use '
              '${AppInfo.name}.',
              style: AppText.small.copyWith(color: AppColors.danger),
            ),
          ),
        ],
        const SizedBox(height: 14),
        CheckCard(
          checked: accepted,
          onChanged: onAcceptedChanged,
          child: Text(
            'I understand ${AppInfo.name} is a tracking tool and does not '
            'provide medical advice.',
            style: AppText.cardBody.copyWith(color: AppColors.ink),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final document in ['Terms of Use', 'Privacy Policy'])
              AppLink(
                label: document,
                style: AppText.smallStrong.copyWith(
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.primary,
                ),
                onTap: () => showNotReady(context, document),
              ),
          ],
        ),
      ],
    );
  }
}
