import 'package:flutter/material.dart';

import '../../state/protocol_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/dates.dart';
import '../../widgets/app_button.dart';
import '../../widgets/dark_panel.dart';
import 'home_actions.dart';

/// The next dose with a countdown.
class UpcomingCard extends StatelessWidget {
  const UpcomingCard({super.key, required this.event, required this.now});

  final DoseEvent event;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final time = event.time;
    final muted = AppText.small.copyWith(color: AppColors.onNightMuted);
    return DarkPanel(
      glow: Alignment.topRight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 6,
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 15,
                color: AppColors.onNightMuted,
              ),
              Text(
                'UPCOMING',
                style: AppText.eyebrow.copyWith(color: AppColors.onNightMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: AppColors.surface.withValues(alpha: 0.15),
              ),
            ),
            child: Text(
              '${event.protocol.compound.name}  •  ${event.dose.label}',
              style: AppText.small.copyWith(color: AppColors.onNightBody),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            spacing: 20,
            children: [
              _Countdown(left: time.difference(now)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text(formatDate(time), style: muted),
                    Text(
                      formatRelativeDay(time, now),
                      style: AppText.fieldValue.copyWith(
                        color: AppColors.surface,
                      ),
                    ),
                    Text(
                      formatTime(time.hour, time.minute),
                      style: AppText.body.copyWith(
                        color: AppColors.onNightBody,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: AppButton(
                  label: 'Log dose now',
                  showArrow: false,
                  onPressed: () => takeDose(context, event),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: () => rescheduleDose(context, event),
                  icon: const Icon(Icons.calendar_today_outlined, size: 17),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Reschedule'),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.surface,
                    textStyle: AppText.button,
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.left});

  final Duration left;

  (String, String) get _label {
    if (left.isNegative) return ('Due', 'NOW');
    // Rounds up, so "1 hour" never shows as 0.
    final minutes = (left.inSeconds / 60).ceil();
    if (minutes < 60) return ('$minutes', 'MIN');
    if (minutes <= 48 * 60) {
      final hours = (minutes / 60).round();
      return ('$hours', hours == 1 ? 'HOUR' : 'HOURS');
    }
    return ('${(minutes / (24 * 60)).round()}', 'DAYS');
  }

  /// Fills up during the last day before the dose.
  double get _progress =>
      1 - (left.inMinutes / const Duration(days: 1).inMinutes).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final (value, unit) = _label;
    return MergeSemantics(
      child: SizedBox.square(
        dimension: 92,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: CircularProgressIndicator(
                value: _progress,
                strokeWidth: 6,
                color: AppColors.accent,
                backgroundColor: AppColors.surface.withValues(alpha: 0.18),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Text(
                      value,
                      style: AppText.headlineBold.copyWith(
                        fontSize: 24,
                        height: 1.1,
                        color: AppColors.surface,
                      ),
                    ),
                    Text(
                      unit,
                      style: AppText.fieldLabel.copyWith(
                        color: AppColors.onNightMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
