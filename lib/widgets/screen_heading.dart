import 'package:flutter/material.dart';

import '../theme/app_text.dart';

class ScreenHeading extends StatelessWidget {
  const ScreenHeading({
    super.key,
    this.eyebrow,
    required this.title,
    required this.description,
    this.centered = false,
  });

  final String? eyebrow;
  final String title;
  final String description;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final align = centered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (eyebrow case final eyebrow?) ...[
          Text(eyebrow.toUpperCase(), style: AppText.eyebrow, textAlign: align),
          const SizedBox(height: 11),
        ],
        Semantics(
          header: true,
          child: Text(title, style: AppText.headline, textAlign: align),
        ),
        const SizedBox(height: 7),
        Text(description, style: AppText.body, textAlign: align),
      ],
    );
  }
}
