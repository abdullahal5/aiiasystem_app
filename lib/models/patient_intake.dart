import 'body_metrics.dart';
import 'body_side.dart';
import 'emergency_contact.dart';
import 'medical_history.dart';
import 'tracking_goal.dart';

/// Everything the patient answered during onboarding.
class PatientIntake {
  const PatientIntake({
    required this.goal,
    required this.metrics,
    required this.photos,
    required this.history,
    required this.contact,
  });

  final TrackingGoal goal;
  final BodyMetrics metrics;
  final Map<BodySide, String> photos;
  final MedicalHistory history;
  final EmergencyContact contact;
}
