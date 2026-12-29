import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_link.dart';
import '../../widgets/screen_heading.dart';

class FirstProtocolStep extends StatelessWidget {
  const FirstProtocolStep({
    super.key,
    required this.onSetUp,
    required this.onCalculator,
    required this.onSkip,
  });

  final VoidCallback onSetUp;
  final VoidCallback onCalculator;
  final VoidCallback onSkip;

  static const _benefits = [
    (Icons.notifications_none_rounded, 'Private reminders'),
    (Icons.refresh_rounded, 'Site rotation'),
    (Icons.trending_up_rounded, 'Progress timeline'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 1.58,
            child: Image.asset(
              'assets/images/protocol_hero.jpg',
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const ScreenHeading(
          eyebrow: 'Your first value',
          title: 'Set up your first protocol.',
          description:
              'Add the schedule provided by your clinician. ${AppInfo.name} '
              'will organize reminders, inventory and logging without '
              'recommending a dose.',
          centered: true,
        ),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 10,
          children: [
            for (final (icon, label) in _benefits)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  Icon(icon, size: 18, color: AppColors.body),
                  Text(label, style: AppText.small),
                ],
              ),
          ],
        ),
        const SizedBox(height: 20),
        AppButton(
          label: 'Set up first protocol',
          elevated: true,
          onPressed: onSetUp,
        ),
        const SizedBox(height: 14),
        AppLink(
          label: 'Try the calculator first',
          style: AppText.link,
          onTap: onCalculator,
        ),
        const SizedBox(height: 6),
        AppLink(
          label: 'Skip for now',
          style: AppText.link.copyWith(color: AppColors.body),
          onTap: onSkip,
        ),
      ],
    );
  }
}
