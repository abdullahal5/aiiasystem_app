import 'package:flutter/material.dart';

import 'chat_screen.dart';
import 'patient/patient_screen.dart';
import 'patient/patient_tab.dart';
import 'review_screen.dart';
import 'visits/visit_screen.dart';

Future<void> _push(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

Future<void> openVisit(BuildContext context, int appointmentId) =>
    _push(context, VisitScreen(appointmentId: appointmentId));

Future<void> openPatient(
  BuildContext context,
  int patientId, {
  PatientTab tab = PatientTab.overview,
}) => _push(context, PatientScreen(patientId: patientId, initialTab: tab));

Future<void> openChat(BuildContext context, int patientId) =>
    _push(context, ChatScreen(patientId: patientId));

Future<void> openReview(BuildContext context, ReviewKind kind) =>
    _push(context, ReviewScreen(initial: kind));
