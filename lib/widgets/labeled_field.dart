import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Label above an input, with optional helper text below.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.child,
    this.helper,
  });

  final String label;
  final Widget child;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 7,
      children: [
        Text(label.toUpperCase(), style: AppText.fieldLabelStrong),
        child,
        if (helper case final helper?)
          Text(helper, style: AppText.small.copyWith(color: AppColors.muted)),
      ],
    );
  }
}

/// Bold title that separates groups of fields.
class GroupTitle extends StatelessWidget {
  const GroupTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppText.smallStrong.copyWith(color: AppColors.ink));
}
