import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../../state/protocol_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/dates.dart';
import '../../widgets/app_card.dart';
import '../../widgets/icon_tile.dart';
import '../../widgets/initials_tile.dart';
import '../../widgets/status_pill.dart';
import 'home_actions.dart';

class TodaySection extends StatelessWidget {
  const TodaySection({
    super.key,
    required this.events,
    required this.next,
    required this.now,
  });

  final List<DoseEvent> events;
  final DoseEvent? next;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return _Empty(next: next, now: now);
    return Column(
      spacing: 10,
      children: [for (final event in events) _DoseCard(event: event, now: now)],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.next, required this.now});

  final DoseEvent? next;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final next = this.next;
    final String message;
    if (next == null) {
      message = 'You have no more doses scheduled.';
    } else {
      final day = formatRelativeDay(next.time, now);
      message =
          'Your next dose is ${next.protocol.compound.name}, '
          '${day == 'Tomorrow' ? 'tomorrow' : day} at '
          '${formatTime(next.time.hour, next.time.minute)}.';
    }
    return AppCard(
      radius: 20,
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          const IconTile(icon: Icons.calendar_today_outlined, size: 44),
          const SizedBox(height: 12),
          Text('Nothing scheduled today', style: AppText.cardTitle),
          const SizedBox(height: 4),
          Text(message, textAlign: TextAlign.center, style: AppText.cardBody),
        ],
      ),
    );
  }
}

class _DoseCard extends StatelessWidget {
  const _DoseCard({required this.event, required this.now});

  final DoseEvent event;
  final DateTime now;

  Widget get _status => switch (event.log?.action) {
    DoseAction.taken => const StatusPill(
      label: 'Taken',
      icon: Icons.check_rounded,
      color: AppColors.success,
      background: AppColors.successSurface,
    ),
    DoseAction.skipped => const StatusPill(
      label: 'Skipped',
      icon: Icons.skip_next_rounded,
      color: AppColors.body,
      background: AppColors.control,
    ),
    null when event.time.isBefore(now) => const StatusPill(
      label: 'Due',
      icon: Icons.schedule_rounded,
      color: AppColors.warning,
      background: AppColors.warningSurface,
    ),
    null => const StatusPill(
      label: 'Upcoming',
      icon: Icons.schedule_rounded,
      color: AppColors.blue,
      background: AppColors.infoSurface,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final compound = event.protocol.compound;
    return AppCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Column(
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              InitialsTile(compound.initials),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(compound.name, style: AppText.cardTitle),
                    Text(
                      '${event.dose.label} · '
                      '${formatTime(event.time.hour, event.time.minute)}',
                      style: AppText.small,
                    ),
                  ],
                ),
              ),
              _status,
            ],
          ),
          Row(
            spacing: 8,
            children: event.log == null
                ? [
                    _action(
                      'Take',
                      Icons.check_rounded,
                      AppColors.success,
                      AppColors.successSurface,
                      () => takeDose(context, event),
                    ),
                    _action(
                      'Skip',
                      Icons.skip_next_rounded,
                      AppColors.body,
                      AppColors.control,
                      () => skipDose(context, event),
                    ),
                  ]
                : [
                    _action(
                      'Undo',
                      Icons.undo_rounded,
                      AppColors.body,
                      AppColors.control,
                      () => AppScope.of(context).protocols.undoLog(event),
                    ),
                  ],
          ),
        ],
      ),
    );
  }

  Widget _action(
    String label,
    IconData icon,
    Color color,
    Color background,
    VoidCallback onPressed,
  ) => Expanded(
    child: TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: color,
        backgroundColor: background,
        textStyle: AppText.button,
        minimumSize: const Size.fromHeight(44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
