import 'package:flutter/material.dart';

import '../../../models/doctor/doctor_application.dart';
import '../../../state/app_scope.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/avatar.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/info_banner.dart';
import '../../../widgets/panel_card.dart';
import '../../../widgets/square_icon_button.dart';
import '../doctor_navigation.dart';
import '../doctor_tab.dart';
import '../review_screen.dart';
import '../visits/visit_actions.dart';
import '../visits/visit_card.dart';

/// "Dr. Sarah Chen", also when the title was typed at sign up.
String doctorName(String? name) {
  final text = (name ?? '').trim();
  if (text.isEmpty) return 'Doctor';
  final titled = RegExp(r'^dr\.?\s', caseSensitive: false).hasMatch(text);
  return titled ? text : 'Dr. $text';
}

class DoctorHomeTab extends StatelessWidget {
  const DoctorHomeTab({
    super.key,
    required this.services,
    required this.onOpenTab,
  });

  final AppServices services;
  final ValueChanged<DoctorTab> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final doctor = services.doctor;
    final now = services.now();
    final next = doctor.appointments.next;
    final today = doctor.appointments.today;
    final inReview = doctor.account.status == VerificationStatus.inReview;
    const gap = SizedBox(height: 22);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      children: [
        _Header(services: services, now: now),
        gap,
        if (inReview) ...[
          const InfoBanner(
            icon: Icons.hourglass_top_rounded,
            title: 'Verification in progress',
            message:
                'We are reviewing your documents. This takes 1 to 3 business '
                'days.',
          ),
          gap,
        ],
        SectionLabel(
          'Up next',
          trailing: Text(switch (today.length) {
            0 => 'No visits today',
            1 => '1 visit today',
            final count => '$count visits today',
          }, style: AppText.small.copyWith(color: AppColors.ink)),
        ),
        const SizedBox(height: 12),
        if (next == null)
          EmptyState(
            icon: Icons.event_available_outlined,
            title: 'Nothing scheduled',
            message: inReview
                ? 'Visits appear here once you are verified.'
                : 'Book a visit to fill your schedule.',
          )
        else
          NextVisitCard(
            visit: next,
            patient: doctor.patients.byId(next.patientId)!,
            now: now,
          ),
        const SizedBox(height: 16),
        PanelCard(
          title: 'Overview',
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  _Stat(
                    count: doctor.patients.all.length,
                    label: 'Active patients',
                    color: AppColors.mintSurface,
                    onTap: () => onOpenTab(DoctorTab.patients),
                  ),
                  _Stat(
                    count: doctor.patients.labsToReview.length,
                    label: 'Labs to review',
                    color: AppColors.warningSurface,
                    onTap: () => openReview(context, ReviewKind.labs),
                  ),
                  _Stat(
                    count: doctor.patients.refills.length,
                    label: 'Refill requests',
                    color: AppColors.dangerSurface,
                    onTap: () => openReview(context, ReviewKind.refills),
                  ),
                ],
              ),
            ),
          ],
        ),
        gap,
        const SectionLabel('Quick actions'),
        const SizedBox(height: 12),
        Row(
          spacing: 12,
          children: [
            _QuickAction(
              icon: Icons.edit_calendar_rounded,
              color: AppColors.blue,
              label: 'Book',
              onTap: () => bookVisit(context),
            ),
            _QuickAction(
              icon: Icons.medication_rounded,
              color: AppColors.danger,
              label: 'Refill',
              onTap: () => openReview(context, ReviewKind.refills),
            ),
          ],
        ),
        gap,
        const SectionLabel('Today’s schedule'),
        const SizedBox(height: 12),
        if (today.isEmpty)
          Text('No visits left today.', style: AppText.body)
        else
          for (final visit in today)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VisitTile(
                visit: visit,
                patient: doctor.patients.byId(visit.patientId)!,
                now: now,
              ),
            ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.services, required this.now});

  final AppServices services;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final profile = services.session.profile;
    final patients = services.doctor.patients;
    final waiting =
        patients.labsToReview.isNotEmpty || patients.refills.isNotEmpty;
    return Row(
      children: [
        Avatar(
          initials: profile?.initials ?? '',
          photoPath: services.doctor.account.application?.photoPath,
          size: 48,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                now.hour < 12
                    ? 'Good morning'
                    : now.hour < 18
                    ? 'Good afternoon'
                    : 'Good evening',
                style: AppText.small.copyWith(color: AppColors.muted),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(doctorName(profile?.name), style: AppText.title),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        SquareIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Needs your attention',
          badge: waiting,
          onPressed: () => openReview(
            context,
            patients.labsToReview.isEmpty && patients.refills.isNotEmpty
                ? ReviewKind.refills
                : ReviewKind.labs,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.count,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final int count;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: Material(
            color: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      '$count',
                      style: AppText.fieldValue.copyWith(fontSize: 22),
                    ),
                    Text(label, style: AppText.small.copyWith(height: 1.3)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        child: AppCard(
          elevated: true,
          padding: const EdgeInsets.all(12),
          onTap: onTap,
          child: Column(
            spacing: 6,
            children: [
              Icon(icon, color: color),
              Text(label, style: AppText.itemTitle),
            ],
          ),
        ),
      ),
    );
  }
}
