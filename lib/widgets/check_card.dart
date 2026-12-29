import 'package:flutter/material.dart';

import 'app_card.dart';
import 'app_checkbox.dart';

/// Card with a leading checkbox. The whole card is tappable.
class CheckCard extends StatelessWidget {
  const CheckCard({
    super.key,
    required this.checked,
    required this.onChanged,
    required this.child,
  });

  final bool checked;
  final ValueChanged<bool> onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        checked: checked,
        child: AppCard(
          selected: checked,
          padding: const EdgeInsets.all(14),
          onTap: () => onChanged(!checked),
          child: Row(
            children: [
              AppCheckbox(checked: checked),
              const SizedBox(width: 12),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
