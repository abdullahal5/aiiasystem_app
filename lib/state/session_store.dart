import 'package:flutter/foundation.dart';

import '../models/body_metrics.dart';
import '../models/patient_intake.dart';
import '../models/user_profile.dart';

/// The signed-in person.
class SessionStore extends ChangeNotifier {
  UserProfile? _profile;
  PatientIntake? _intake;

  UserProfile? get profile => _profile;
  PatientIntake? get intake => _intake;
  UnitSystem get units => _intake?.metrics.units ?? UnitSystem.imperial;

  void signIn(UserProfile profile) {
    _profile = profile;
    notifyListeners();
  }

  void signOut() {
    _profile = null;
    _intake = null;
    notifyListeners();
  }

  void saveIntake(PatientIntake intake) {
    _intake = intake;
    notifyListeners();
  }
}
