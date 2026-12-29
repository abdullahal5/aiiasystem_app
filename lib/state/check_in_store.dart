import 'package:flutter/foundation.dart';

import '../utils/dates.dart';

enum Symptom {
  great('Feeling great', 'No notable effects'),
  nausea('Nausea', _advice),
  fatigue('Fatigue', _advice),
  headache('Headache', _advice),
  digestive('Digestive discomfort', _advice),
  siteReaction('Injection site reaction', _advice),
  other('Something else', _advice);

  const Symptom(this.label, this.detail);

  final String label;
  final String detail;

  static const _advice =
      'Contact your clinician if it is severe or does not improve';
}

/// Daily weight, water and symptoms. Water and symptoms reset each day.
class CheckInStore extends ChangeNotifier {
  CheckInStore({required this.now});

  final DateTime Function() now;

  static const glassesGoal = 8;
  static const maxGlasses = 20;

  double? _weightKg;
  DateTime? _weightAt;
  int _glasses = 0;
  DateTime? _glassesAt;
  Symptom? _symptom;
  DateTime? _symptomAt;

  bool _isToday(DateTime? at) => at != null && isSameDay(at, now());

  /// Latest known weight, from any day.
  double? get weightKg => _weightKg;
  bool get weightLoggedToday => _isToday(_weightAt);
  int get glasses => _isToday(_glassesAt) ? _glasses : 0;
  Symptom? get symptom => _isToday(_symptomAt) ? _symptom : null;

  static const total = 3;
  int get completed => [
    weightLoggedToday,
    glasses >= glassesGoal,
    symptom != null,
  ].where((done) => done).length;

  void logWeight(double kg) {
    _weightKg = kg;
    _weightAt = now();
    notifyListeners();
  }

  void setGlasses(int value) {
    _glasses = value.clamp(0, maxGlasses);
    _glassesAt = now();
    notifyListeners();
  }

  void logSymptom(Symptom value) {
    _symptom = value;
    _symptomAt = now();
    notifyListeners();
  }
}
