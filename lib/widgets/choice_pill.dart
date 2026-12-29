import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_card.dart';

/// Small selectable box, used in rows of options.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.body;
    return Semantics(
      button: true,
      selected: selected,
      child: AppCard(
        selected: selected,
        radius: 12,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13),
        onTap: onTap,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: 5,
            children: [
              if (icon case final icon?) Icon(icon, size: 16, color: color),
              Text(label, style: AppText.smallStrong.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
