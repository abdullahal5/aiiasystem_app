import 'package:flutter/material.dart';

import '../theme/app_text.dart';
import 'app_card.dart';
import 'app_checkbox.dart';
import 'icon_tile.dart';

/// One option in a single-choice list.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: AppCard(
          selected: selected,
          elevated: true,
          radius: 20,
          padding: const EdgeInsets.all(15),
          onTap: onTap,
          child: Row(
            children: [
              IconTile(icon: icon),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.cardTitle),
                    const SizedBox(height: 6),
                    Text(description, style: AppText.cardBody),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AppCheckbox(checked: selected, round: true),
            ],
          ),
        ),
      ),
    );
  }
}
