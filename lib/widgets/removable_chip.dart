import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class RemovableChip extends StatelessWidget {
  const RemovableChip({super.key, required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Text(label),
      labelStyle: AppText.smallStrong,
      onDeleted: onRemove,
      deleteIcon: const Icon(Icons.close_rounded, size: 16),
      deleteIconColor: AppColors.primary,
      deleteButtonTooltipMessage: 'Remove $label',
      backgroundColor: AppColors.mint,
      side: const BorderSide(color: AppColors.mintBorder),
      shape: const StadiumBorder(),
    );
  }
}
