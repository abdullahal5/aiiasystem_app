import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../../state/check_in_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_card.dart';
import '../../widgets/icon_tile.dart';
import '../navigation.dart';
import '../protocol/protocol_card.dart';
import 'check_in_section.dart';
import 'home_actions.dart';
import 'today_section.dart';
import 'upcoming_card.dart';

/// Home once the patient has at least one protocol.
class Dashboard extends StatelessWidget {
  const Dashboard({super.key, required this.services});

  /// Passed in so this rebuilds whenever its parent does.
  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final now = services.now();
    final store = services.protocols;
    final next = store.nextDose();
    final checkIns = services.checkIns;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      children: [
        if (next != null) ...[
          UpcomingCard(event: next, now: now),
          const SizedBox(height: 22),
        ],
        const _SectionTitle('Today', detail: 'Scheduled items'),
        TodaySection(events: store.today, next: next, now: now),
        const SizedBox(height: 22),
        const _SectionTitle('Quick actions', detail: 'Log or calculate'),
        const _QuickActions(),
        const SizedBox(height: 22),
        _SectionTitle(
          'Daily check-in',
          detail: '${checkIns.completed} of ${CheckInStore.total} complete',
        ),
        CheckInSection(store: checkIns, units: services.session.units),
        const SizedBox(height: 22),
        _SectionTitle(
          store.protocols.length == 1 ? 'Active protocol' : 'Active protocols',
          detail: 'Tap to view',
        ),
        for (final protocol in store.protocols)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ProtocolCard(
              protocol: protocol,
              onTap: () => openProtocolDetails(context, protocol),
            ),
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 12,
        children: [
          Flexible(
            child: Semantics(
              header: true,
              child: Text(title.toUpperCase(), style: AppText.eyebrow),
            ),
          ),
          Flexible(
            child: Text(
              detail,
              textAlign: TextAlign.end,
              style: AppText.small.copyWith(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final actions = <(IconData, String, VoidCallback)>[
      (
        Icons.calculate_outlined,
        'Calculator',
        () => openCalculator(Navigator.of(context), AppScope.of(context).now()),
      ),
      (Icons.trending_up_rounded, 'Log weight', () => logWeight(context)),
      (Icons.monitor_heart_outlined, 'Log symptom', () => logSymptom(context)),
      (
        Icons.calendar_today_outlined,
        'Calendar',
        () => showUpcomingDoses(context),
      ),
    ];
    return Row(
      spacing: 8,
      children: [
        for (final (icon, label, onTap) in actions)
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
              onTap: onTap,
              child: Column(
                spacing: 8,
                children: [
                  IconTile(icon: icon, size: 42),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: AppText.smallStrong.copyWith(
                        color: AppColors.body,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
