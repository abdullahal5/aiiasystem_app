import 'package:flutter/material.dart';

import '../../../models/doctor/appointment.dart';
import '../../../state/app_scope.dart';
import '../../../utils/dates.dart';
import '../../../widgets/app_message.dart';
import '../../../widgets/app_sheet.dart';
import '../../../widgets/confirm_dialog.dart';
import 'book_visit_sheet.dart';
import 'reschedule_sheet.dart';
import 'video_visit_screen.dart';

String visitTimeLabel(Appointment visit, DateTime now) =>
    '${formatRelativeDay(visit.start, now)}  •  '
    '${formatTime(visit.start.hour, visit.start.minute)}  •  '
    '${visit.kind.label}  •  ${Appointment.length.inMinutes} min';

/// Opens the video room, or starts an in-person visit.
Future<void> joinVisit(BuildContext context, Appointment visit) async {
  final services = AppScope.of(context);
  final name = services.doctor.patients.byId(visit.patientId)?.name ?? '';
  services.doctor.appointments.join(visit);
  if (visit.kind == VisitKind.inPerson) {
    showAppMessage(context, 'Visit with $name started.');
    return;
  }
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => VideoVisitScreen(patientId: visit.patientId),
    ),
  );
}

Future<void> rescheduleVisit(BuildContext context, Appointment visit) async {
  final services = AppScope.of(context);
  final store = services.doctor.appointments;
  final start = await showAppSheet<DateTime>(
    context,
    eyebrow: 'Appointment',
    title: 'Reschedule visit',
    builder: (_) => RescheduleSheet(visit: visit),
  );
  if (start == null) return;
  store.reschedule(visit, start);
  if (!context.mounted) return;
  showAppMessage(
    context,
    'Moved to ${formatMoment(start, services.now())}.',
    onUndo: () => store.replace(visit),
  );
}

void completeVisit(BuildContext context, Appointment visit) {
  final store = AppScope.of(context).doctor.appointments..complete(visit);
  showAppMessage(
    context,
    'Visit completed.',
    onUndo: () => store.replace(visit),
  );
}

Future<void> cancelVisit(BuildContext context, Appointment visit) async {
  final doctor = AppScope.of(context).doctor;
  final name = doctor.patients.byId(visit.patientId)?.name ?? 'this patient';
  final confirmed = await showConfirmDialog(
    context,
    title: 'Cancel this visit?',
    message: 'The visit with $name will be removed from your schedule.',
    confirmLabel: 'Cancel visit',
    cancelLabel: 'Keep visit',
    destructive: true,
  );
  if (!confirmed) return;
  doctor.appointments.cancel(visit);
  if (!context.mounted) return;
  showAppMessage(
    context,
    'Visit cancelled.',
    tone: MessageTone.info,
    onUndo: () => doctor.appointments.replace(visit),
  );
}

/// Books a visit, optionally for a patient that is already known.
Future<void> bookVisit(BuildContext context, {int? patientId}) async {
  final services = AppScope.of(context);
  final doctor = services.doctor;
  if (doctor.patients.all.isEmpty) {
    showAppMessage(
      context,
      'You can book visits once you have a patient.',
      tone: MessageTone.info,
    );
    return;
  }
  final draft = await showAppSheet<VisitDraft>(
    context,
    eyebrow: 'Appointment',
    title: 'Book a visit',
    builder: (_) => BookVisitSheet(patientId: patientId),
  );
  if (draft == null) return;
  final visit = doctor.appointments.book(
    patientId: draft.patientId!,
    start: draft.start!,
    reason: draft.reason.trim().isEmpty ? 'Follow-up' : draft.reason.trim(),
    kind: draft.kind,
  );
  if (!context.mounted) return;
  final name = doctor.patients.byId(visit.patientId)!.name;
  showAppMessage(
    context,
    '$name booked for ${formatMoment(visit.start, services.now())}.',
  );
}
