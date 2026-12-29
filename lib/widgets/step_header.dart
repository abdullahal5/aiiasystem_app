import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'square_icon_button.dart';

/// Back button, progress [indicator] and "2 of 6".
class StepHeader extends StatelessWidget {
  const StepHeader({
    super.key,
    required this.label,
    required this.indicator,
    required this.onBack,
  });

  final String label;
  final Widget indicator;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SquareIconButton(
          icon: Icons.chevron_left_rounded,
          tooltip: 'Back',
          onPressed: onBack,
        ),
        const SizedBox(width: 12),
        Expanded(child: ExcludeSemantics(child: indicator)),
        const SizedBox(width: 10),
        Text(
          label,
          semanticsLabel: 'Step $label',
          style: AppText.smallStrong.copyWith(color: AppColors.body),
        ),
      ],
    );
  }
}

/// One bar that fills up. [value] is from 0 to 1.
class ContinuousProgress extends StatelessWidget {
  const ContinuousProgress({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<double>(end: value),
      duration: const Duration(milliseconds: 250),
      builder: (_, value, _) => LinearProgressIndicator(
        value: value,
        minHeight: 5,
        borderRadius: BorderRadius.circular(3),
        color: AppColors.primary,
        backgroundColor: AppColors.track,
      ),
    );
  }
}

/// One short bar for each step.
class SegmentedProgress extends StatelessWidget {
  const SegmentedProgress({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 6,
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 5,
              decoration: BoxDecoration(
                color: i < done ? AppColors.primary : AppColors.track,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ],
    );
  }
}
