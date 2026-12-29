import 'package:flutter/foundation.dart';

import '../../models/doctor/doctor_application.dart';

/// The signed-in doctor's application and whether it was approved.
class DoctorAccountStore extends ChangeNotifier {
  DoctorApplication? _application;
  VerificationStatus _status = VerificationStatus.notSubmitted;

  DoctorApplication? get application => _application;
  VerificationStatus get status => _status;

  void submit(DoctorApplication application) {
    _application = application;
    _status = VerificationStatus.inReview;
    notifyListeners();
  }

  /// Called when the review team has approved the application.
  void approve() {
    _status = VerificationStatus.approved;
    notifyListeners();
  }

  void clear() {
    _application = null;
    _status = VerificationStatus.notSubmitted;
    notifyListeners();
  }
}
