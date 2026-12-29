enum HealthCondition {
  thyroid(
    'Thyroid / Endocrine Disorders',
    'Hashimoto’s, hypothyroidism, or active nodule monitoring.',
  ),
  diabetes(
    'Type 2 Diabetes / Metabolic Syndrome',
    'Insulin resistance, HbA1c elevation over 5.7%.',
  ),
  cardiovascular(
    'Cardiovascular History',
    'Hypertension, arrhythmias, or vascular conditions.',
  ),
  kidneyLiver(
    'Kidney / Liver Conditions',
    'Hepatic clearance impairment or renal filtration markers.',
  );

  const HealthCondition(this.title, this.detail);

  final String title;
  final String detail;
}

class Medication {
  const Medication({required this.name, this.dose = '', this.schedule = ''});

  final String name;
  final String dose;
  final String schedule;

  String get summary =>
      [dose, schedule].where((part) => part.isNotEmpty).join(' • ');
}

/// "None" answers and specific answers always exclude each other.
class MedicalHistory {
  const MedicalHistory({
    this.allergies = const [],
    this.noAllergies = false,
    this.medications = const [],
    this.conditions = const {},
    this.noConditions = false,
  });

  final List<String> allergies;
  final bool noAllergies;
  final List<Medication> medications;
  final Set<HealthCondition> conditions;
  final bool noConditions;

  /// What is still unanswered, or null when the screening is complete.
  String? get issue {
    if (allergies.isEmpty && !noAllergies) {
      return 'Add your allergies, or confirm you have none';
    }
    if (conditions.isEmpty && !noConditions) {
      return 'Select your health conditions, or none of the above';
    }
    return null;
  }

  bool hasAllergy(String name) =>
      allergies.any((a) => a.toLowerCase() == name.trim().toLowerCase());

  MedicalHistory addAllergy(String name) =>
      name.trim().isEmpty || hasAllergy(name)
      ? this
      : _copyWith(allergies: [...allergies, name.trim()], noAllergies: false);

  MedicalHistory removeAllergy(String name) =>
      _copyWith(allergies: [...allergies]..remove(name));

  MedicalHistory withNoAllergies(bool value) =>
      _copyWith(allergies: value ? const [] : allergies, noAllergies: value);

  MedicalHistory addMedication(Medication medication) =>
      _copyWith(medications: [...medications, medication]);

  MedicalHistory replaceMedication(int index, Medication medication) =>
      _copyWith(medications: [...medications]..[index] = medication);

  MedicalHistory removeMedication(int index) =>
      _copyWith(medications: [...medications]..removeAt(index));

  MedicalHistory toggleCondition(HealthCondition condition) {
    final next = {...conditions};
    if (!next.remove(condition)) next.add(condition);
    return _copyWith(conditions: next, noConditions: false);
  }

  MedicalHistory withNoConditions(bool value) =>
      _copyWith(conditions: value ? const {} : conditions, noConditions: value);

  MedicalHistory _copyWith({
    List<String>? allergies,
    bool? noAllergies,
    List<Medication>? medications,
    Set<HealthCondition>? conditions,
    bool? noConditions,
  }) => MedicalHistory(
    allergies: allergies ?? this.allergies,
    noAllergies: noAllergies ?? this.noAllergies,
    medications: medications ?? this.medications,
    conditions: conditions ?? this.conditions,
    noConditions: noConditions ?? this.noConditions,
  );
}
