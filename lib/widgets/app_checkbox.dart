import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Visual check mark only. The row around it handles taps.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.checked, this.round = false});

  final bool checked;
  final bool round;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: checked ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(round ? 12 : 7),
        border: Border.all(
          color: checked ? AppColors.primary : AppColors.controlBorder,
          width: 1.5,
        ),
      ),
      child: checked
          ? const Icon(Icons.check_rounded, size: 16, color: AppColors.surface)
          : null,
    );
  }
}
