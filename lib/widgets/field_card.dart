import 'package:flutter/material.dart';

import '../theme/app_text.dart';
import 'app_card.dart';

enum FieldVariant { light, strong }

/// Caps label above any kind of input. Base for all form fields.
class FieldCard extends StatelessWidget {
  const FieldCard({
    super.key,
    required this.label,
    required this.child,
    this.variant = FieldVariant.strong,
    this.trailing,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(16, 15, 16, 11),
  });

  final String label;
  final Widget child;
  final FieldVariant variant;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label.toUpperCase(),
            style: switch (variant) {
              FieldVariant.light => AppText.fieldLabel,
              FieldVariant.strong => AppText.fieldLabelStrong,
            },
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
    return AppCard(
      padding: padding,
      onTap: onTap,
      child: trailing == null
          ? content
          : Row(
              children: [
                Expanded(child: content),
                const SizedBox(width: 8),
                trailing!,
              ],
            ),
    );
  }
}
