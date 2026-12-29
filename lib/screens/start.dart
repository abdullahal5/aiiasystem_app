import 'package:flutter/material.dart';

import '../app.dart';
import '../models/doctor/doctor_application.dart';
import '../models/user_profile.dart';
import '../state/app_scope.dart';

/// Opens the first screen for the signed-in person and forgets the rest.
void openStart(NavigatorState navigator, AppServices services) {
  final route = switch (services.session.profile?.role) {
    UserRole.doctor
        when services.doctor.account.status ==
            VerificationStatus.notSubmitted =>
      AppRoutes.doctorOnboarding,
    UserRole.doctor => AppRoutes.doctorHome,
    _ => AppRoutes.home,
  };
  navigator.pushNamedAndRemoveUntil(route, (_) => false);
}

/// Signs out and returns to Welcome.
void signOut(NavigatorState navigator, AppServices services) {
  services.session.signOut();
  services.doctor.clear();
  navigator.pushNamedAndRemoveUntil(AppRoutes.welcome, (_) => false);
}
