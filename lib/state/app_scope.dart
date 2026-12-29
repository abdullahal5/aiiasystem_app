import 'package:flutter/widgets.dart';

import '../app_info.dart';
import '../services/auth_service.dart';
import 'check_in_store.dart';
import 'doctor/appointment_store.dart';
import 'doctor/chat_store.dart';
import 'doctor/doctor_account_store.dart';
import 'doctor/patient_store.dart';
import 'protocol_store.dart';
import 'session_store.dart';

/// Everything screens share. Built once, and replaceable in tests.
class AppServices {
  AppServices({
    AuthService? auth,
    this.now = DateTime.now,
    this.tourMode = AppInfo.tourMode,
  }) : auth = auth ?? DemoAuthService(),
       session = SessionStore(),
       protocols = ProtocolStore(now: now),
       checkIns = CheckInStore(now: now),
       doctor = DoctorServices(now: now);

  final DateTime Function() now;

  /// See [AppInfo.tourMode].
  final bool tourMode;
  final AuthService auth;
  final SessionStore session;
  final ProtocolStore protocols;
  final CheckInStore checkIns;
  final DoctorServices doctor;
}

/// Stores used only by the doctor side.
class DoctorServices {
  DoctorServices({required DateTime Function() now})
    : account = DoctorAccountStore(),
      patients = PatientStore(now: now),
      appointments = AppointmentStore(now: now),
      chats = ChatStore(now: now);

  final DoctorAccountStore account;
  final PatientStore patients;
  final AppointmentStore appointments;
  final ChatStore chats;

  /// Forgets everything, for signing out.
  void clear() {
    account.clear();
    patients.clear();
    appointments.clear();
    chats.clear();
  }
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.services;

  @override
  bool updateShouldNotify(AppScope old) => services != old.services;
}
