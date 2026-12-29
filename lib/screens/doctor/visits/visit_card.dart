import 'package:flutter/material.dart';

import '../../../models/doctor/appointment.dart';
import '../../../models/doctor/patient_record.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_link.dart';
import '../doctor_navigation.dart';
import '../widgets/person_row.dart';
import 'visit_actions.dart';

/// The next visit with its main actions.
class NextVisitCard extends StatelessWidget {
  const NextVisitCard({
    super.key,
    required this.visit,
    required this.patient,
    required this.now,
  });

  final Appointment visit;
  final PatientRecord patient;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final video = visit.kind == VisitKind.video;
    return AppCard(
      radius: 20,
      elevated: true,
      padding: const EdgeInsets.all(14),
      onTap: () => openVisit(context, visit.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          PersonRow(
            name: patient.name,
            subtitle: patient.summary(now),
            trailing: AppLink(
              label: 'Details ›',
              style: AppText.smallStrong,
              onTap: () => openVisit(context, visit.id),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.mintSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              spacing: 8,
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 17,
                  color: AppColors.primary,
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      visitTimeLabel(visit, now),
                      style: AppText.small.copyWith(color: AppColors.ink),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(visit.reason, style: AppText.small),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: AppButton(
                  label: video ? 'Join Visit' : 'Start Visit',
                  showArrow: false,
                  height: 44,
                  onPressed: () => joinVisit(context, visit),
                ),
              ),
              Expanded(
                child: AppButton(
                  label: 'Reschedule',
                  outlined: true,
                  showArrow: false,
                  height: 44,
                  onPressed: () => rescheduleVisit(context, visit),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One line in a list of visits.
class VisitTile extends StatelessWidget {
  const VisitTile({
    super.key,
    required this.visit,
    required this.patient,
    required this.now,
    this.showDay = false,
  });

  final Appointment visit;
  final PatientRecord patient;
  final DateTime now;

  /// For lists that mix several days.
  final bool showDay;

  @override
  Widget build(BuildContext context) {
    final time = formatTime(visit.start.hour, visit.start.minute);
    return AppCard(
      onTap: () => openVisit(context, visit.id),
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
      child: Row(
        spacing: 12,
        children: [
          SizedBox(
            width: 52,
            child: Text(
              showDay
                  ? '${formatMonthDay(visit.start)}\n$time'
                  : time.replaceFirst(' ', '\n'),
              style: AppText.smallStrong,
            ),
          ),
          Expanded(
            child: PersonRow(
              name: patient.name,
              subtitle: visit.status == VisitStatus.scheduled
                  ? '${visit.kind.label}  •  ${visit.reason}'
                  : '${visit.status.label}  •  ${visit.reason}',
              trailing: rowChevron,
            ),
          ),
        ],
      ),
    );
  }
}
