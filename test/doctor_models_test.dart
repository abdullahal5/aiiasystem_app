import 'package:flutter_test/flutter_test.dart';
import 'package:peptide/models/doctor/appointment.dart';
import 'package:peptide/models/doctor/doctor_application.dart';
import 'package:peptide/models/doctor/health_data.dart';
import 'package:peptide/models/doctor/prescription.dart';
import 'package:peptide/state/app_scope.dart';
import 'package:peptide/tour/doctor_samples.dart';
import 'package:peptide/utils/dates.dart';

final _now = DateTime(2025, 4, 16, 9, 2);

void main() {
  late AppServices services;
  late DoctorServices doctor;
  setUp(() {
    services = AppServices(now: () => _now, tourMode: true);
    DoctorSamples.seed(services);
    doctor = services.doctor;
  });

  test('professional details must fit together', () {
    final valid = DoctorSamples.professional(const ProfessionalInfo(), _now);
    expect(valid.issue(_now), isNull);
    expect(valid.copyWith(years: 40).issue(_now), contains('experience'));
    expect(
      valid.copyWith(birthDate: DateTime(2010)).issue(_now),
      contains('date of birth'),
    );
  });

  test('an expired license is refused and samples repair it', () {
    final valid = DoctorSamples.license(const LicenseInfo(), _now);
    expect(valid.issue(_now), isNull);
    final expired = valid.copyWith(expires: _now);
    expect(expired.issue(_now), contains('expired'));
    expect(DoctorSamples.license(expired, _now).issue(_now), isNull);
  });

  test('only required documents block, and a hospital needs a department', () {
    var documents = const DoctorDocuments();
    for (final item in DoctorDocument.values.where((d) => d.required)) {
      expect(documents.issue, isNotNull);
      documents = documents.add(item, 'a.pdf').add(item, 'b.pdf');
    }
    expect(documents.issue, isNull);
    expect(documents.of(DoctorDocument.license), hasLength(2));
    expect(documents.clear(DoctorDocument.license).issue, isNotNull);

    final clinic = DoctorSamples.practice.copyWith(department: '');
    expect(clinic.issue, isNull);
    expect(clinic.copyWith(kind: PracticeKind.hospital).issue, isNotNull);
  });

  test('booked times are not offered and visits cannot overlap', () {
    final visits = doctor.appointments;
    final day = addDays(_now, 1);
    final booked = visits.upcoming.firstWhere((a) => isSameDay(a.start, day));
    final slots = visits.freeSlots(day);
    expect(slots, isNot(contains(booked.start)));
    for (final slot in visits.freeSlots(_now)) {
      expect(slot.isAfter(_now), isTrue);
      expect(visits.upcoming.any((a) => a.overlaps(slot)), isFalse);
    }
    visits.cancel(booked);
    expect(visits.freeSlots(day), contains(booked.start));
  });

  test('a visit can be completed only after it began', () {
    final visit = doctor.appointments.next!;
    expect(visit.canComplete(_now), isFalse);
    doctor.appointments.join(visit);
    final joined = doctor.appointments.byId(visit.id)!;
    expect(joined.canComplete(_now), isTrue);
    doctor.appointments.complete(joined);
    expect(doctor.appointments.past.first.status, VisitStatus.completed);
    expect(doctor.appointments.upcoming.any((a) => a.id == visit.id), isFalse);
  });

  test('medicines keep their real route and write their instructions', () {
    final tirzepatide = Medicine.named('Tirzepatide');
    expect(tirzepatide.routes, isNot(contains(MedicineRoute.oral)));
    final draft = const PrescriptionDraft()
        .withMedicine(tirzepatide)
        .withAmount(5);
    expect(draft.issue, isNull);
    expect(draft.instructions, 'Inject 5 mg under the skin once weekly.');
    expect(draft.withAmount(0).issue, isNotNull);
    // A dose for one medicine must never carry over to another.
    expect(draft.withMedicine(Medicine.named('Levothyroxine')).amount, isNull);
  });

  test('warns about allergies, duplicates and the same group', () {
    final monami = doctor.patients.byId(1)!;
    expect(
      monami.warningsFor(Medicine.named('Semaglutide')).single,
      contains('GLP-1'),
    );
    expect(
      monami.warningsFor(Medicine.named('Tirzepatide')).single,
      contains('already takes'),
    );
    expect(monami.warningsFor(Medicine.named('Lisinopril')), isEmpty);
    expect(
      doctor.patients.byId(3)!.warningsFor(Medicine.named('Metformin')).single,
      contains('allergic'),
    );
  });

  test('a dose change updates the instructions', () {
    final item = doctor.patients.byId(1)!.active.first;
    doctor.patients.changeDose(1, item, 7.5);
    final changed = doctor.patients.byId(1)!.active.first;
    expect(changed.dose.label, '7.5 mg');
    expect(changed.instructions, contains('7.5 mg'));
  });

  test('refills can be approved and undone; stopping drops the request', () {
    final store = doctor.patients;
    final request = store.refills.first;
    final undo = store.answerRefill(request, approve: true);
    expect(store.prescriptionOf(request)!.refills, 3);
    expect(store.refills, hasLength(2));
    undo();
    expect(store.prescriptionOf(request)!.refills, 0);
    expect(store.refills.first, request);
    store.discontinue(request.patientId, store.prescriptionOf(request)!);
    expect(store.refills, isNot(contains(request)));
  });

  test('nutrition numbers come from the same meals', () {
    final log = doctor.patients.byId(1)!.nutrition!;
    final day = log.days.last;
    expect(day.kcal, 128 * 4 + 135 * 4 + 54 * 9);
    final shares = Macro.values.map(day.percentOf).reduce((a, b) => a + b);
    expect(shares, closeTo(100, 1));
  });

  test('the sample practice matches its totals', () {
    expect(doctor.patients.all, hasLength(6));
    expect(doctor.patients.labsToReview, hasLength(4));
    expect(doctor.patients.refills, hasLength(3));
  });

  test('signing out forgets the patients', () {
    doctor.clear();
    expect(doctor.patients.all, isEmpty);
    expect(doctor.appointments.upcoming, isEmpty);
    expect(doctor.chats.patientIds, isEmpty);
    expect(doctor.account.status, VerificationStatus.notSubmitted);
  });

  test('time labels', () {
    expect(
      formatTimeRange(DateTime(2025, 1, 1, 10, 30), DateTime(2025, 1, 1, 11)),
      '10:30 – 11:00 AM',
    );
    expect(
      formatTimeRange(
        DateTime(2025, 1, 1, 11, 45),
        DateTime(2025, 1, 1, 12, 15),
      ),
      '11:45 AM – 12:15 PM',
    );
  });
}
