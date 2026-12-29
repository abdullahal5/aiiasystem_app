import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_card.dart';

/// Card with a small caps title and rows separated by lines.
class PanelCard extends StatelessWidget {
  const PanelCard({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 20,
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(title, trailing: trailing),
          const SizedBox(height: 12),
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const Divider(height: 25, color: AppColors.border),
            child,
          ],
        ],
      ),
    );
  }
}

/// Small caps title above a group.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(text.toUpperCase(), style: AppText.eyebrow),
        ),
      ),
      ?trailing,
    ],
  );
}

/// Name on the left, value on the right.
class ValueRow extends StatelessWidget {
  const ValueRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        spacing: 16,
        children: [
          Text(label, style: AppText.small.copyWith(color: AppColors.muted)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppText.itemTitle,
            ),
          ),
        ],
      ),
    );
  }
}
