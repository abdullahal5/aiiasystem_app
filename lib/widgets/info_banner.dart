import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

enum BannerTone {
  info(AppColors.mintSurface, AppColors.primary),
  warning(AppColors.warningSurface, AppColors.warning);

  const BannerTone(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.title,
    required this.message,
    this.tone = BannerTone.info,
    this.icon = Icons.shield_outlined,
  });

  /// The reminder that appears next to every calculation.
  const InfoBanner.calculationSupport({super.key, this.tone = BannerTone.info})
    : title = 'Calculation support only',
      message = 'Confirm with your prescribing clinician.',
      icon = Icons.shield_outlined;

  final String title;
  final String message;
  final BannerTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = tone.foreground;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.smallStrong.copyWith(color: color)),
                Text(message, style: AppText.small.copyWith(color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
