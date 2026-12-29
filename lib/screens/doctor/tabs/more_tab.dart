import 'package:flutter/material.dart';

import '../../../models/doctor/doctor_application.dart';
import '../../../state/app_scope.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_sheet.dart';
import '../../../widgets/avatar.dart';
import '../../../widgets/confirm_dialog.dart';
import '../../../widgets/icon_tile.dart';
import '../../../widgets/panel_card.dart';
import '../../../widgets/status_pill.dart';
import '../../start.dart';
import '../doctor_navigation.dart';
import '../onboarding/progress_timeline.dart';
import '../review_screen.dart';
import '../widgets/person_row.dart';
import 'doctor_home_tab.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key, required this.services});

  final AppServices services;

  void _sheet(BuildContext context, String title, Widget child) =>
      showAppSheet<void>(
        context,
        eyebrow: 'Your account',
        title: title,
        builder: (_) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: child,
        ),
      );

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You can sign in again at any time.',
      confirmLabel: 'Log out',
    );
    if (confirmed && context.mounted) signOut(Navigator.of(context), services);
  }

  @override
  Widget build(BuildContext context) {
    final profile = services.session.profile;
    final account = services.doctor.account;
    final application = account.application;
    final approved = account.status == VerificationStatus.approved;
    final rows = <(IconData, String, VoidCallback)>[
      if (application != null) ...[
        (
          Icons.badge_outlined,
          'Professional profile',
          () => _sheet(
            context,
            'Professional profile',
            _ProfileDetails(application),
          ),
        ),
        (
          Icons.local_hospital_outlined,
          'Clinic and hospital',
          () => _sheet(
            context,
            'Clinic and hospital',
            _Practices([application.practice, ...application.otherPractices]),
          ),
        ),
      ],
      (
        Icons.verified_user_outlined,
        'Verification',
        () => _sheet(
          context,
          'Verification',
          ProgressTimeline(
            done: switch (account.status) {
              VerificationStatus.notSubmitted => 1,
              VerificationStatus.inReview => 3,
              VerificationStatus.approved => 4,
            },
          ),
        ),
      ),
      (
        Icons.science_outlined,
        'Labs to review',
        () => openReview(context, ReviewKind.labs),
      ),
      (
        Icons.medication_outlined,
        'Refill requests',
        () => openReview(context, ReviewKind.refills),
      ),
      (Icons.logout_rounded, 'Log out', () => _signOut(context)),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        Text('More', style: AppText.headline),
        const SizedBox(height: 16),
        AppCard(
          radius: 20,
          elevated: true,
          child: Row(
            spacing: 14,
            children: [
              Avatar(
                initials: profile?.initials ?? '',
                photoPath: application?.photoPath,
                size: 60,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 5,
                  children: [
                    Text(doctorName(profile?.name), style: AppText.fieldValue),
                    if (application?.professional.specialty case final s?)
                      Text(s.label, style: AppText.small),
                    StatusPill(
                      label: approved ? 'Verified' : 'Verification in progress',
                      icon: approved
                          ? Icons.verified_rounded
                          : Icons.hourglass_top_rounded,
                      color: approved ? AppColors.success : AppColors.warning,
                      background: approved
                          ? AppColors.successSurface
                          : AppColors.warningSurface,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final (icon, label, action) in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              onTap: action,
              child: Row(
                spacing: 12,
                children: [
                  IconTile(icon: icon, size: 38),
                  Expanded(child: Text(label, style: AppText.itemTitle)),
                  rowChevron,
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ProfileDetails extends StatelessWidget {
  const _ProfileDetails(this.application);

  final DoctorApplication application;

  @override
  Widget build(BuildContext context) {
    final info = application.professional;
    final license = application.license;
    String date(DateTime? d) =>
        d == null ? '–' : '${formatMonthDay(d)}, ${d.year}';
    return Column(
      spacing: 14,
      children: [
        PanelCard(
          title: 'Background',
          children: [
            ValueRow(
              label: 'Specialization',
              value: info.specialty?.label ?? '–',
            ),
            ValueRow(label: 'Experience', value: '${info.years} years'),
            ValueRow(
              label: 'Degree',
              value: [
                ?info.degree?.label,
                if (info.additional.trim().isNotEmpty) info.additional.trim(),
              ].join(', '),
            ),
            Text(application.introduction, style: AppText.body),
          ],
        ),
        PanelCard(
          title: 'License',
          children: [
            ValueRow(label: 'Number', value: license.number),
            ValueRow(label: 'Authority', value: license.authority ?? '–'),
            ValueRow(label: 'Valid until', value: date(license.expires)),
            ValueRow(label: 'Registration', value: license.registration),
          ],
        ),
      ],
    );
  }
}

class _Practices extends StatelessWidget {
  const _Practices(this.items);

  final List<Practice> items;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 14,
    children: [
      for (final item in items)
        PanelCard(
          title: item.kind.label,
          children: [
            ValueRow(label: 'Name', value: item.name),
            if (item.department.trim().isNotEmpty)
              ValueRow(label: 'Department', value: item.department),
            ValueRow(label: 'Address', value: item.address),
            ValueRow(label: 'Contact', value: item.phone),
          ],
        ),
    ],
  );
}
