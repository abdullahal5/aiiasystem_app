import 'package:flutter/material.dart';

import '../../../models/doctor/health_data.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/status_pill.dart';

/// Low, Normal or High, with an icon so color is never the only sign.
class LevelPill extends StatelessWidget {
  const LevelPill(this.level, {super.key});

  final VitalLevel level;

  @override
  Widget build(BuildContext context) {
    final normal = level == VitalLevel.normal;
    return StatusPill(
      label: level.label,
      icon: switch (level) {
        VitalLevel.low => Icons.arrow_downward_rounded,
        VitalLevel.normal => Icons.check_rounded,
        VitalLevel.high => Icons.arrow_upward_rounded,
      },
      color: normal ? AppColors.success : AppColors.warning,
      background: normal ? AppColors.successSurface : AppColors.warningSurface,
    );
  }
}
