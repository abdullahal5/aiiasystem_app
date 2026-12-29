import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Small button for the end of a row.
class CompactButton extends StatelessWidget {
  const CompactButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback onPressed;
  final bool outlined;

  /// Says more than [label] when several buttons look the same.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: outlined ? AppColors.surface : AppColors.primary,
        foregroundColor: outlined ? AppColors.primary : AppColors.surface,
        textStyle: AppText.smallStrong,
        minimumSize: const Size(72, 36),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: outlined
              ? const BorderSide(color: AppColors.primary)
              : BorderSide.none,
        ),
      ),
      child: Text(label, semanticsLabel: semanticLabel),
    );
  }
}
