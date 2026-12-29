import 'package:flutter/material.dart';

import '../theme/app_text.dart';
import 'app_card.dart';
import 'icon_tile.dart';

/// Says why a list is empty and what to do next.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 20,
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          IconTile(icon: icon, size: 44),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: AppText.sectionTitle),
          const SizedBox(height: 4),
          Text(message, textAlign: TextAlign.center, style: AppText.body),
          if (action case final action?) ...[
            const SizedBox(height: 16),
            action,
          ],
        ],
      ),
    );
  }
}
