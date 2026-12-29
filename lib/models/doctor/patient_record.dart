import 'doctor_application.dart' show ageOn;
import 'health_data.dart';
import 'prescription.dart';

enum Sex {
  female('F'),
  male('M');

  const Sex(this.short);

  final String short;
}

class ClinicalNote {
  const ClinicalNote(this.date, this.text);

  final DateTime date;
  final String text;
}

/// Everything a doctor sees about one patient.
class PatientRecord {
  const PatientRecord({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.sex,
    required this.message,
    this.conditions = const [],
    this.allergies = const [],
    this.prescriptions = const [],
    this.plans = const [],
    this.labs = const [],
    this.notes = const [],
    this.vitals,
    this.weights = const [],
    this.goalWeight,
    this.measurements = const [],
    this.nutrition,
  });

  final int id;
  final String name;
  final DateTime birthDate;
  final Sex sex;

  /// What the patient wrote about their visit.
  final String message;
  final List<String> conditions;
  final List<String> allergies;
  final List<Prescription> prescriptions;
  final List<CarePlan> plans;
  final List<LabReport> labs;
  final List<ClinicalNote> notes;
  final Vitals? vitals;

  /// In pounds, oldest first.
  final List<DataPoint> weights;
  final double? goalWeight;
  final List<Measurement> measurements;
  final NutritionLog? nutrition;

  List<Prescription> get active =>
      prescriptions.where((item) => item.isActive).toList();
  List<Prescription> get stopped =>
      prescriptions.where((item) => !item.isActive).toList();

  /// "35 yr · F"
  String basics(DateTime today) =>
      '${ageOn(birthDate, today)} yr  •  ${sex.short}';

  /// Basics with the main condition and medicine.
  String summary(DateTime today) => [
    basics(today),
    ?conditions.firstOrNull,
    ?active.firstOrNull?.medicine.name,
  ].join('  •  ');

  /// Reasons to think twice before prescribing [medicine].
  List<String> warningsFor(Medicine medicine) => [
    for (final allergy in allergies)
      if (allergy.toLowerCase() == medicine.name.toLowerCase())
        '$name is allergic to $allergy.',
    for (final current in active)
      if (current.medicine.name == medicine.name)
        '$name already takes ${medicine.name} ${current.dose.label}.'
      else if (medicine.group != null &&
          current.medicine.group == medicine.group)
        '$name already takes ${current.medicine.name}, '
            'also a ${medicine.group} medicine.',
  ];

  PatientRecord copyWith({
    List<Prescription>? prescriptions,
    List<CarePlan>? plans,
    List<LabReport>? labs,
    List<ClinicalNote>? notes,
  }) => PatientRecord(
    id: id,
    name: name,
    birthDate: birthDate,
    sex: sex,
    message: message,
    conditions: conditions,
    allergies: allergies,
    prescriptions: prescriptions ?? this.prescriptions,
    plans: plans ?? this.plans,
    labs: labs ?? this.labs,
    notes: notes ?? this.notes,
    vitals: vitals,
    weights: weights,
    goalWeight: goalWeight,
    measurements: measurements,
    nutrition: nutrition,
  );
}

/// A patient asking for more of an active medicine.
class RefillRequest {
  const RefillRequest({
    required this.id,
    required this.patientId,
    required this.prescriptionId,
    required this.requested,
  });

  final int id;
  final int patientId;
  final int prescriptionId;
  final DateTime requested;
}
