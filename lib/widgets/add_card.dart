import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'dashed_border.dart';

/// Dashed card that adds something to the list above it.
class AddCard extends StatelessWidget {
  const AddCard({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: DashedBorder(
        color: AppColors.mintBorder,
        radius: 16,
        child: Material(
          color: AppColors.mintSurface,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  const Icon(
                    Icons.add_circle_outline_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  Flexible(child: Text(label, style: AppText.link)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
