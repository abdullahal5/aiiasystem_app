import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'field_card.dart';

/// Value with minus and plus buttons. Hold a button to change it quickly, or
/// tap the value to enter it directly.
class StepperField extends StatelessWidget {
  const StepperField({
    super.key,
    required this.label,
    required this.value,
    required this.onStep,
    required this.onEdit,
    this.unit,
  });

  final String label;
  final String value;
  final String? unit;

  /// Called with -1 or 1.
  final ValueChanged<int> onStep;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return FieldCard(
      label: label,
      onTap: onEdit,
      padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            tooltip: 'Decrease $label',
            onStep: () => onStep(-1),
          ),
          const SizedBox(width: 8),
          _StepButton(
            icon: Icons.add_rounded,
            tooltip: 'Increase $label',
            onStep: () => onStep(1),
          ),
        ],
      ),
      child: Text.rich(
        TextSpan(
          text: value,
          children: [
            if (unit != null) TextSpan(text: ' $unit', style: AppText.caption),
          ],
        ),
        style: AppText.fieldValue,
      ),
    );
  }
}

class _StepButton extends StatefulWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onStep,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onStep;

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  Timer? _repeat;

  void _start() => _repeat = Timer.periodic(
    const Duration(milliseconds: 80),
    (_) => widget.onStep(),
  );

  void _stop() => _repeat?.cancel();

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.tooltip,
      child: GestureDetector(
        onLongPressStart: (_) => _start(),
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        child: Material(
          color: AppColors.control,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: widget.onStep,
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(
              dimension: 44,
              child: Icon(widget.icon, size: 20, color: AppColors.primary),
            ),
          ),
        ),
      ),
    );
  }
}
