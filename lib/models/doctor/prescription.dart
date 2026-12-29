import '../dose.dart';

enum MedicineRoute {
  oral('Oral', 'Take', 'by mouth'),
  subcutaneous('Subcutaneous', 'Inject', 'under the skin'),
  intramuscular('Intramuscular', 'Inject', 'into the muscle');

  const MedicineRoute(this.label, this.verb, this.place);

  final String label;
  final String verb;
  final String place;
}

enum MedicineFrequency {
  daily('Once daily'),
  twiceDaily('Twice daily'),
  nightly('Nightly'),
  weekly('Once weekly'),
  asNeeded('As needed');

  const MedicineFrequency(this.label);

  final String label;
}

class Medicine {
  const Medicine(
    this.name, {
    this.routes = const [MedicineRoute.oral],
    this.unit = DoseUnit.mg,
    this.frequency = MedicineFrequency.daily,
    this.group,
  });

  final String name;

  /// Ways this medicine can be given. The first is the usual one.
  final List<MedicineRoute> routes;
  final DoseUnit unit;
  final MedicineFrequency frequency;

  /// Medicines in the same group are normally not combined.
  final String? group;

  static const _injected = [MedicineRoute.subcutaneous];

  static const catalog = [
    Medicine(
      'Tirzepatide',
      routes: _injected,
      frequency: MedicineFrequency.weekly,
      group: 'GLP-1',
    ),
    Medicine(
      'Semaglutide',
      routes: [MedicineRoute.subcutaneous, MedicineRoute.oral],
      frequency: MedicineFrequency.weekly,
      group: 'GLP-1',
    ),
    Medicine('Liraglutide', routes: _injected, group: 'GLP-1'),
    Medicine('Metformin', frequency: MedicineFrequency.twiceDaily),
    Medicine(
      'Atorvastatin',
      frequency: MedicineFrequency.nightly,
      group: 'Statin',
    ),
    Medicine(
      'Rosuvastatin',
      frequency: MedicineFrequency.nightly,
      group: 'Statin',
    ),
    Medicine('Clopidogrel'),
    Medicine('Lisinopril'),
    Medicine('Levothyroxine', unit: DoseUnit.mcg),
    Medicine('Insulin glargine', routes: _injected, unit: DoseUnit.units),
  ];

  static Medicine named(String name) =>
      catalog.firstWhere((medicine) => medicine.name == name);
}

class DoseChange {
  const DoseChange(this.date, this.dose);

  final DateTime date;
  final Dose dose;
}

class Prescription {
  const Prescription({
    required this.id,
    required this.medicine,
    required this.doses,
    required this.frequency,
    required this.route,
    required this.refills,
    required this.instructions,
    this.stoppedOn,
  });

  final int id;
  final Medicine medicine;

  /// Every dose so far, oldest first. Never empty.
  final List<DoseChange> doses;
  final MedicineFrequency frequency;
  final MedicineRoute route;
  final int refills;
  final String instructions;
  final DateTime? stoppedOn;

  Dose get dose => doses.last.dose;
  bool get isActive => stoppedOn == null;

  Prescription copyWith({
    List<DoseChange>? doses,
    int? refills,
    String? instructions,
  }) => Prescription(
    id: id,
    medicine: medicine,
    doses: doses ?? this.doses,
    frequency: frequency,
    route: route,
    refills: refills ?? this.refills,
    instructions: instructions ?? this.instructions,
    stoppedOn: stoppedOn,
  );

  Prescription stopped(DateTime on) => Prescription(
    id: id,
    medicine: medicine,
    doses: doses,
    frequency: frequency,
    route: route,
    refills: refills,
    instructions: instructions,
    stoppedOn: on,
  );

  /// Null when [amount] cannot be prescribed as the next dose.
  static String? amountIssue(double? amount) =>
      (amount ?? 0) <= 0 ? 'Enter a dose above zero' : null;
}

/// "Inject 5 mg under the skin once weekly."
String instructionsFor(
  MedicineRoute route,
  Dose dose,
  MedicineFrequency frequency,
) =>
    '${route.verb} ${dose.label} ${route.place} '
    '${frequency.label.toLowerCase()}.';

/// A prescription while it is being written.
class PrescriptionDraft {
  const PrescriptionDraft({
    this.medicine,
    this.amount,
    this.frequency,
    this.route,
    this.refills = 3,
    this.customInstructions,
  });

  static const maxRefills = 12;

  final Medicine? medicine;
  final double? amount;
  final MedicineFrequency? frequency;
  final MedicineRoute? route;
  final int refills;

  /// What the doctor typed. Null follows the other fields.
  final String? customInstructions;

  Dose? get dose {
    final (medicine, amount) = (this.medicine, this.amount);
    if (medicine == null || amount == null || amount <= 0) return null;
    return Dose(amount, medicine.unit);
  }

  String get instructions {
    if (customInstructions case final custom?) return custom;
    final (dose, route, frequency) = (this.dose, this.route, this.frequency);
    if (dose == null || route == null || frequency == null) return '';
    return instructionsFor(route, dose, frequency);
  }

  String? get issue {
    if (medicine == null) return 'Choose a medication';
    if (Prescription.amountIssue(amount) case final issue?) return issue;
    if (frequency == null) return 'Choose how often it is taken';
    if (route == null) return 'Choose a route';
    if (instructions.trim().isEmpty) return 'Write the instructions';
    return null;
  }

  /// Changes the medicine and its usual route and frequency.
  PrescriptionDraft withMedicine(Medicine next) => PrescriptionDraft(
    medicine: next,
    amount: next == medicine ? amount : null,
    frequency: next.frequency,
    route: next.routes.first,
    refills: refills,
  );

  PrescriptionDraft withAmount(double? next) => PrescriptionDraft(
    medicine: medicine,
    amount: next,
    frequency: frequency,
    route: route,
    refills: refills,
    customInstructions: customInstructions,
  );

  PrescriptionDraft copyWith({
    MedicineFrequency? frequency,
    MedicineRoute? route,
    int? refills,
    String? customInstructions,
  }) => PrescriptionDraft(
    medicine: medicine,
    amount: amount,
    frequency: frequency ?? this.frequency,
    route: route ?? this.route,
    refills: refills ?? this.refills,
    customInstructions: customInstructions ?? this.customInstructions,
  );
}

/// A treatment plan with a goal and dates.
class CarePlan {
  const CarePlan({
    required this.title,
    required this.protocol,
    required this.goal,
    required this.start,
    required this.end,
  });

  static const protocols = [
    'GLP-1 titration',
    'Weight maintenance',
    'Glucose control',
    'Recovery support',
  ];

  final String title;
  final String protocol;
  final String goal;
  final DateTime start;
  final DateTime end;
}

class CarePlanDraft {
  const CarePlanDraft({
    this.title = '',
    this.protocol,
    this.goal = '',
    this.start,
    this.end,
  });

  final String title;
  final String? protocol;
  final String goal;
  final DateTime? start;
  final DateTime? end;

  String? get issue {
    final (start, end) = (this.start, this.end);
    if (title.trim().isEmpty) return 'Name the plan';
    if (protocol == null) return 'Choose a protocol';
    if (goal.trim().isEmpty) return 'Enter a clinical goal';
    if (start == null) return 'Select a start date';
    if (end == null) return 'Select an end date';
    if (!end.isAfter(start)) return 'The end date must be after the start';
    return null;
  }

  CarePlan build() => CarePlan(
    title: title.trim(),
    protocol: protocol!,
    goal: goal.trim(),
    start: start!,
    end: end!,
  );

  CarePlanDraft copyWith({
    String? title,
    String? protocol,
    String? goal,
    DateTime? start,
    DateTime? end,
  }) => CarePlanDraft(
    title: title ?? this.title,
    protocol: protocol ?? this.protocol,
    goal: goal ?? this.goal,
    start: start ?? this.start,
    end: end ?? this.end,
  );
}
