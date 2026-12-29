import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_card.dart';
import 'icon_tile.dart';

/// Titled group of related inputs.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            children: [
              IconTile(icon: icon, size: 30, color: AppColors.infoIcon),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: AppText.sectionTitle)),
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}
