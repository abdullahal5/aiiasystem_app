import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';

/// The stages of joining. Shown before, during and after verification.
class ProgressTimeline extends StatelessWidget {
  const ProgressTimeline({super.key, required this.done});

  /// How many stages are finished.
  final int done;

  static const _stages = [
    ('Personal Information', 'Basic details and contact info'),
    ('Professional Information', 'Medical credentials and license'),
    ('Documents Verification', 'Upload required documents'),
    ('Review & Approval', 'We’ll verify your information'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (i, (title, subtitle)) in _stages.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 18,
              children: [
                Column(
                  children: [
                    _Dot(number: i + 1, done: i < done),
                    if (i < _stages.length - 1)
                      Expanded(
                        child: Container(
                          width: 4,
                          color: i < done
                              ? AppColors.primaryDisabled
                              : AppColors.track,
                        ),
                      ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < _stages.length - 1 ? 38 : 0,
                    ),
                    child: Semantics(
                      value: i < done ? 'Done' : 'To do',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: AppText.itemTitle),
                          Text(
                            subtitle,
                            style: AppText.small.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.number, required this.done});

  final int number;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: done ? AppColors.primary : AppColors.muted,
          shape: BoxShape.circle,
          border: Border.all(
            color: done ? AppColors.primaryDisabled : AppColors.track,
            width: 5,
          ),
        ),
        child: done
            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
            : Text(
                '$number',
                textScaler: TextScaler.noScaling,
                style: AppText.smallStrong.copyWith(
                  color: AppColors.surface,
                  height: 1,
                ),
              ),
      ),
    );
  }
}
