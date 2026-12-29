import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  /// Shows a dot for something new.
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Badge(
        isLabelVisible: badge,
        smallSize: 8,
        backgroundColor: AppColors.danger,
        child: Icon(icon, size: 22, color: AppColors.ink),
      ),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}
