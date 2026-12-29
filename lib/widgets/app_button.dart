import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Full-width button with a trailing arrow.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.elevated = false,
    this.showArrow = true,
    this.icon,
    this.color = AppColors.primary,
    this.height = 52,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final bool outlined;

  /// Adds the soft teal glow used on the main call to action.
  final bool elevated;
  final bool showArrow;

  /// Shown before the label.
  final IconData? icon;
  final Color color;

  /// Shorter for buttons inside a card.
  final double height;

  static final _radius = BorderRadius.circular(12);

  @override
  Widget build(BuildContext context) {
    final foreground = outlined ? color : AppColors.surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          if (elevated && onPressed != null)
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: outlined ? AppColors.surface : color,
          foregroundColor: foreground,
          disabledBackgroundColor: AppColors.primaryDisabled,
          minimumSize: Size.fromHeight(height),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: _radius,
            side: outlined ? BorderSide(color: color) : BorderSide.none,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                style: AppText.button.copyWith(color: foreground),
              ),
            ),
            if (showArrow) ...[
              const SizedBox(width: 12),
              Icon(Icons.arrow_forward_rounded, size: 18, color: foreground),
            ],
          ],
        ),
      ),
    );
  }
}
