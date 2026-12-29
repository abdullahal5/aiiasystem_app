import 'dart:async';

import 'package:flutter/material.dart';

import '../../../models/doctor/appointment.dart';
import '../../../models/doctor/patient_record.dart';
import '../../../state/app_scope.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/screen_top_bar.dart';
import '../../../widgets/square_icon_button.dart';
import '../../../widgets/status_pill.dart';
import '../doctor_navigation.dart';
import '../patient/overview_sections.dart';
import '../patient/patient_tab.dart';
import '../widgets/person_row.dart';
import 'visit_actions.dart';

/// "Starts in 28 minutes" and similar.
String visitHeadline(Appointment visit, DateTime now) {
  switch (visit.status) {
    case VisitStatus.completed:
      return 'This visit is complete';
    case VisitStatus.cancelled:
      return 'This visit was cancelled';
    case VisitStatus.scheduled:
  }
  if (visit.joined) return 'Visit in progress';
  final minutes = (visit.start.difference(now).inSeconds / 60).ceil();
  if (minutes <= 0) return 'It is time for this visit';
  if (minutes < 60) {
    return 'Appointment starts in $minutes '
        '${minutes == 1 ? 'minute' : 'minutes'}';
  }
  if (isSameDay(visit.start, now)) {
    final hours = (minutes / 60).round();
    return 'Appointment starts in $hours ${hours == 1 ? 'hour' : 'hours'}';
  }
  final day = formatRelativeDay(visit.start, now);
  return 'Appointment is ${day == 'Tomorrow' ? 'tomorrow' : 'on $day'}';
}

class VisitScreen extends StatefulWidget {
  const VisitScreen({super.key, required this.appointmentId});

  final int appointmentId;

  @override
  State<VisitScreen> createState() => _VisitScreenState();
}

class _VisitScreenState extends State<VisitScreen> {
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(
      const Duration(seconds: 20),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final doctor = services.doctor;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([doctor.appointments, doctor.patients]),
          builder: (context, _) {
            final visit = doctor.appointments.byId(widget.appointmentId);
            final patient = visit == null
                ? null
                : doctor.patients.byId(visit.patientId);
            if (visit == null || patient == null) {
              return const ScreenTopBar(title: 'Visit');
            }
            final now = services.now();
            final open = visit.status == VisitStatus.scheduled;
            return Column(
              children: [
                ScreenTopBar(
                  title: open ? 'Upcoming Visit' : 'Past Visit',
                  subtitle: 'With ${patient.name}',
                  trailing: SquareIconButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    tooltip: 'Chat with ${patient.name}',
                    onPressed: () => openChat(context, patient.id),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    children: [
                      _VisitPanel(visit: visit, patient: patient, now: now),
                      const SizedBox(height: 16),
                      SnapshotCard(
                        patient: patient,
                        now: now,
                        onChart: () => openPatient(
                          context,
                          patient.id,
                          tab: PatientTab.chart,
                        ),
                      ),
                      const SizedBox(height: 16),
                      MedicationsCard(
                        patient: patient,
                        onManage: () => openPatient(
                          context,
                          patient.id,
                          tab: PatientTab.plan,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LabsCard(patient: patient),
                      if (open) ...[
                        const SizedBox(height: 20),
                        AppButton(
                          label: 'Cancel Visit',
                          showArrow: false,
                          outlined: true,
                          color: AppColors.danger,
                          onPressed: () => cancelVisit(context, visit),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _VisitPanel extends StatelessWidget {
  const _VisitPanel({
    required this.visit,
    required this.patient,
    required this.now,
  });

  final Appointment visit;
  final PatientRecord patient;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final open = visit.status == VisitStatus.scheduled;
    final video = visit.kind == VisitKind.video;
    final complete = visit.canComplete(now);
    final join = AppButton(
      label: switch ((video, visit.joined)) {
        (true, false) => 'Join video visit',
        (true, true) => 'Rejoin video visit',
        _ => 'Start visit',
      },
      icon: video ? Icons.videocam_outlined : Icons.meeting_room_outlined,
      outlined: visit.joined,
      showArrow: false,
      onPressed: () => joinVisit(context, visit),
    );
    return AppCard(
      radius: 20,
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: StatusPill(
              label: '${visit.status.label} ${video ? 'video visit' : 'visit'}',
              icon: switch (visit.status) {
                VisitStatus.scheduled => Icons.schedule_rounded,
                VisitStatus.completed => Icons.check_rounded,
                VisitStatus.cancelled => Icons.close_rounded,
              },
              color: AppColors.surface,
              background: visit.status == VisitStatus.cancelled
                  ? AppColors.muted
                  : AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            visitHeadline(visit, now),
            style: AppText.fieldValue.copyWith(fontSize: 22, height: 1.25),
          ),
          const SizedBox(height: 6),
          Text(
            open && video
                ? 'Review your notes and test your device before joining the '
                      'video room.'
                : visit.reason,
            style: AppText.body,
          ),
          const SizedBox(height: 14),
          AppCard(
            selected: true,
            onTap: () => openPatient(context, patient.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PersonRow(
                  name: patient.name,
                  subtitle: patient.summary(now),
                  trailing: rowChevron,
                ),
                const Divider(height: 26, color: AppColors.border),
                _Detail(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: isSameDay(visit.start, now)
                      ? 'Today, ${formatMonthDay(visit.start)}'
                      : formatDate(visit.start),
                ),
                const SizedBox(height: 12),
                _Detail(
                  icon: Icons.schedule_rounded,
                  label: 'Time',
                  value:
                      '${formatTimeRange(visit.start, visit.end)}  •  '
                      '${visit.kind.label}  •  '
                      '${Appointment.length.inMinutes} min',
                ),
              ],
            ),
          ),
          if (open) ...[
            const SizedBox(height: 16),
            if (complete) ...[
              AppButton(
                label: 'Mark as Complete',
                icon: Icons.check_rounded,
                showArrow: false,
                onPressed: () => completeVisit(context, visit),
              ),
              const SizedBox(height: 10),
            ],
            if (video || !visit.joined) ...[join, const SizedBox(height: 10)],
            AppButton(
              label: 'Reschedule',
              outlined: true,
              showArrow: false,
              onPressed: () => rescheduleVisit(context, visit),
            ),
          ] else ...[
            const SizedBox(height: 16),
            AppButton(
              label: 'Book a follow-up',
              onPressed: () => bookVisit(context, patientId: patient.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Icon(icon, size: 17, color: AppColors.muted),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppText.small.copyWith(color: AppColors.muted),
                ),
                Text(value, style: AppText.itemTitle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
