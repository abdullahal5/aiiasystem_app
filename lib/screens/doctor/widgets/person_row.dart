import 'package:flutter/material.dart';

import '../../../models/user_profile.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/avatar.dart';

/// Avatar, name and one line about a person.
class PersonRow extends StatelessWidget {
  const PersonRow({
    super.key,
    required this.name,
    required this.subtitle,
    this.trailing,
    this.onDark = false,
    this.strong = false,
  });

  final String name;
  final String subtitle;
  final Widget? trailing;
  final bool onDark;

  /// Emphasizes the line below the name.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? AppColors.surface : AppColors.ink;
    return Row(
      children: [
        Avatar(initials: initialsOf(name)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: (onDark ? AppText.fieldValue : AppText.itemTitle)
                    .copyWith(color: color),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.small.copyWith(
                  color: onDark
                      ? AppColors.mint
                      : strong
                      ? AppColors.ink
                      : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

const rowChevron = Icon(Icons.chevron_right_rounded, color: AppColors.muted);
