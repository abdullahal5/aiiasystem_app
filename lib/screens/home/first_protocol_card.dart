import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_link.dart';

/// Shown on Home until the patient has a protocol.
class FirstProtocolCard extends StatelessWidget {
  const FirstProtocolCard({
    super.key,
    required this.onCreate,
    required this.onCalculator,
  });

  final VoidCallback onCreate;
  final VoidCallback onCalculator;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 24,
      elevated: true,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
      child: Column(
        children: [
          const _Illustration(),
          const SizedBox(height: 6),
          Text('YOUR SPACE IS READY', style: AppText.eyebrow),
          const SizedBox(height: 12),
          Text(
            'Create your first protocol',
            textAlign: TextAlign.center,
            style: AppText.title.copyWith(fontSize: 23),
          ),
          const SizedBox(height: 12),
          Text(
            'Add the schedule supplied by your clinician to unlock reminders, '
            'dose logging, inventory and progress.',
            textAlign: TextAlign.center,
            style: AppText.small,
          ),
          const SizedBox(height: 22),
          AppButton(
            label: 'Create your first protocol',
            elevated: true,
            onPressed: onCreate,
          ),
          const SizedBox(height: 10),
          AppLink(
            label: 'Try the calculator',
            style: AppText.link,
            onTap: onCalculator,
          ),
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) {
    const dot = CircleAvatar(radius: 6, backgroundColor: AppColors.primary);
    return Container(
      width: 230,
      height: 150,
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          radius: 0.75,
          colors: [Color(0xFF9CEBDD), Color(0x009CEBDD)],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(left: 16, top: 34, child: dot),
          const Positioned(right: 12, bottom: 30, child: dot),
          Center(
            child: Container(
              width: 80,
              height: 92,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.medication_outlined,
                size: 38,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
