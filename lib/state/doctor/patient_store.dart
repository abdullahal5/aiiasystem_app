import 'package:flutter/foundation.dart';

import '../../models/doctor/health_data.dart';
import '../../models/doctor/patient_record.dart';
import '../../models/doctor/prescription.dart';
import '../../models/dose.dart';

/// The doctor's patients and everything that can change in their records.
class PatientStore extends ChangeNotifier {
  PatientStore({required this.now});

  /// Refills given when a request is approved.
  static const approvedRefills = 3;

  final DateTime Function() now;
  final _patients = <int, PatientRecord>{};
  final _refills = <RefillRequest>[];
  int _nextId = 1;

  List<PatientRecord> get all => _patients.values.toList();
  PatientRecord? byId(int id) => _patients[id];

  List<PatientRecord> search(String query) {
    final text = query.trim().toLowerCase();
    return all
        .where(
          (patient) =>
              patient.name.toLowerCase().contains(text) ||
              patient.conditions.any((c) => c.toLowerCase().contains(text)),
        )
        .toList();
  }

  /// Requests for a medicine that has been stopped no longer need an answer.
  List<RefillRequest> get refills =>
      _refills.where((r) => prescriptionOf(r)?.isActive ?? false).toList();

  List<(PatientRecord, LabReport)> get labsToReview => [
    for (final patient in all)
      for (final lab in patient.labs)
        if (!lab.reviewed) (patient, lab),
  ];

  Prescription? prescriptionOf(RefillRequest request) =>
      _find(byId(request.patientId), request.prescriptionId);

  void load(Iterable<PatientRecord> patients, Iterable<RefillRequest> refills) {
    _patients
      ..clear()
      ..addEntries(patients.map((patient) => MapEntry(patient.id, patient)));
    _refills
      ..clear()
      ..addAll(refills);
    _nextId = 1000;
    notifyListeners();
  }

  void clear() => load(const [], const []);

  Prescription prescribe(int patientId, PrescriptionDraft draft) {
    final prescription = Prescription(
      id: _nextId++,
      medicine: draft.medicine!,
      doses: [DoseChange(now(), draft.dose!)],
      frequency: draft.frequency!,
      route: draft.route!,
      refills: draft.refills,
      instructions: draft.instructions.trim(),
    );
    final patient = _patients[patientId]!;
    _save(
      patient.copyWith(prescriptions: [...patient.prescriptions, prescription]),
    );
    return prescription;
  }

  void addPlan(int patientId, CarePlan plan) {
    final patient = _patients[patientId]!;
    _save(patient.copyWith(plans: [...patient.plans, plan]));
  }

  void changeDose(int patientId, Prescription prescription, double amount) {
    final dose = Dose(amount, prescription.medicine.unit);
    replace(
      patientId,
      prescription.copyWith(
        doses: [...prescription.doses, DoseChange(now(), dose)],
        // Old instructions would still name the old dose.
        instructions: instructionsFor(
          prescription.route,
          dose,
          prescription.frequency,
        ),
      ),
    );
  }

  void discontinue(int patientId, Prescription prescription) =>
      replace(patientId, prescription.stopped(now()));

  /// Puts back or updates the prescription with the same id.
  void replace(int patientId, Prescription prescription) {
    final patient = _patients[patientId]!;
    _save(
      patient.copyWith(
        prescriptions: [
          for (final item in patient.prescriptions)
            item.id == prescription.id ? prescription : item,
        ],
      ),
    );
  }

  void setReviewed(int patientId, int labId, bool reviewed) {
    final patient = _patients[patientId]!;
    _save(
      patient.copyWith(
        labs: [
          for (final lab in patient.labs)
            lab.id == labId ? lab.withReviewed(reviewed) : lab,
        ],
      ),
    );
  }

  void addNote(int patientId, String text) {
    final patient = _patients[patientId]!;
    _save(
      patient.copyWith(notes: [ClinicalNote(now(), text), ...patient.notes]),
    );
  }

  /// Answers a refill request. The result undoes the answer.
  VoidCallback answerRefill(RefillRequest request, {required bool approve}) {
    final index = _refills.indexOf(request);
    if (index < 0) return () {};
    _refills.removeAt(index);
    if (approve) _addRefills(request, approvedRefills);
    notifyListeners();
    return () {
      if (_refills.contains(request)) return;
      _refills.insert(index.clamp(0, _refills.length), request);
      if (approve) _addRefills(request, -approvedRefills);
      notifyListeners();
    };
  }

  void _addRefills(RefillRequest request, int count) {
    final prescription = prescriptionOf(request);
    if (prescription == null) return;
    replace(
      request.patientId,
      prescription.copyWith(refills: prescription.refills + count),
    );
  }

  void _save(PatientRecord patient) {
    _patients[patient.id] = patient;
    notifyListeners();
  }

  static Prescription? _find(PatientRecord? patient, int id) =>
      patient?.prescriptions.where((item) => item.id == id).firstOrNull;
}
