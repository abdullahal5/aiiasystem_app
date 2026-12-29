import '../models/doctor/appointment.dart';
import '../models/doctor/doctor_application.dart';
import '../models/doctor/health_data.dart';
import '../models/doctor/patient_record.dart';
import '../models/doctor/prescription.dart';
import '../models/dose.dart';
import '../services/auth_service.dart';
import '../state/app_scope.dart';
import '../utils/dates.dart';

/// Invented doctor-side data for tour mode. No person here is real and no dose
/// is a recommendation.
abstract final class DoctorSamples {
  static const profile = DemoAuthService.demoDoctor;

  static const introduction =
      'I help patients reach a healthy weight with careful GLP-1 care and '
      'regular follow-up.';

  static const practice = Practice(
    name: 'Riverside Metabolic Clinic',
    department: 'Endocrinology',
    address: '120 River Street, Springfield',
    phone: '+1 (555) 010-4477',
  );

  static ProfessionalInfo professional(
    ProfessionalInfo current,
    DateTime today,
  ) {
    final born = current.birthDate;
    final birthDate =
        born != null && ageOn(born, today) >= ProfessionalInfo.minAge
        ? born
        : DateTime(today.year - 41, 5, 12);
    return ProfessionalInfo(
      name: current.name.trim().isEmpty ? profile.name : current.name,
      birthDate: birthDate,
      specialty: current.specialty ?? Specialty.endocrinology,
      years: current.years.clamp(
        0,
        ageOn(birthDate, today) - ProfessionalInfo.minAge,
      ),
      degree: current.degree ?? MedicalDegree.md,
      additional: current.additional,
    );
  }

  static Practice practiceFrom(Practice current) {
    String keep(String value, String sample) =>
        value.trim().isEmpty ? sample : value;
    final next = Practice(
      kind: current.kind,
      name: keep(current.name, practice.name),
      department: keep(current.department, practice.department),
      address: keep(current.address, practice.address),
      phone: keep(current.phone, practice.phone),
    );
    return next.issue == null ? next : next.copyWith(phone: practice.phone);
  }

  static LicenseInfo license(LicenseInfo current, DateTime today) {
    final issued = current.issued;
    final expires = current.expires;
    return LicenseInfo(
      number: current.number.trim().isEmpty ? 'MD-204881' : current.number,
      authority: current.authority ?? LicenseInfo.authorities.first,
      issued: issued == null || issued.isAfter(today)
          ? DateTime(today.year - 2, today.month, 1)
          : issued,
      expires: expires == null || !expires.isAfter(today)
          ? DateTime(today.year + 3, today.month, 1)
          : expires,
      registration: current.registration.trim().isEmpty
          ? 'REG-77120'
          : current.registration,
    );
  }

  static DoctorDocuments documents(DoctorDocuments current) {
    var next = current;
    for (final document in DoctorDocument.values) {
      if (document.required && next.of(document).isEmpty) {
        next = next.add(document, 'sample-${document.name}.pdf');
      }
    }
    return next;
  }

  static DoctorApplication application(DateTime today) => DoctorApplication(
    professional: professional(const ProfessionalInfo(years: 12), today),
    license: license(const LicenseInfo(), today),
    documents: documents(const DoctorDocuments()),
    practice: practice,
    introduction: introduction,
  );

  /// Signs in the sample doctor with a working practice.
  static void seed(AppServices services) {
    services.session.signIn(profile);
    fillPractice(services);
  }

  /// Approves the signed-in doctor and adds sample patients, visits and
  /// messages. A submitted application is kept.
  static void fillPractice(AppServices services) {
    final doctor = services.doctor;
    if (doctor.account.application == null) {
      doctor.account.submit(application(services.now()));
    }
    doctor.account.approve();
    if (doctor.patients.all.isNotEmpty) return;
    final now = services.now();
    doctor.patients.load(_patients(now), [
      for (final (id, patient, prescription, days) in [
        (1, 1, 12, 0),
        (2, 3, 31, 1),
        (3, 5, 51, 2),
      ])
        RefillRequest(
          id: id,
          patientId: patient,
          prescriptionId: prescription,
          requested: addDays(now, -days),
        ),
    ]);

    // The next quarter hour that leaves a little time to look around.
    final soon = now.add(const Duration(minutes: 20));
    final first = DateTime(
      soon.year,
      soon.month,
      soon.day,
      soon.hour,
      (soon.minute / 15).ceil() * 15,
    );
    final visits = doctor.appointments;
    DateTime at(int days, int hour, [int minute = 0]) =>
        DateTime(now.year, now.month, now.day + days, hour, minute);
    void past(int patient, DateTime start, String reason) => visits.complete(
      visits.book(
        patientId: patient,
        start: start,
        reason: reason,
        kind: VisitKind.video,
      ),
    );
    past(1, at(-28, 10, 30), 'Dose increase check');
    past(4, at(-7, 14), 'Lab results');
    for (final (patient, start, reason, kind) in [
      (1, first, 'Video follow-up', VisitKind.video),
      (
        2,
        first.add(const Duration(hours: 1)),
        'Side effect review',
        VisitKind.video,
      ),
      (
        3,
        first.add(const Duration(hours: 2)),
        'Blood pressure check',
        VisitKind.inPerson,
      ),
      (4, at(1, 9, 30), 'Plan review', VisitKind.video),
      (6, at(3, 11), 'First consultation', VisitKind.inPerson),
    ]) {
      visits.book(patientId: patient, start: start, reason: reason, kind: kind);
    }

    doctor.chats
      ..receive(
        2,
        'I felt some nausea after yesterday’s dose. Is that expected?',
        now.subtract(const Duration(hours: 3)),
      )
      ..receive(
        1,
        'Hi Dr. Chen, I uploaded my lab results before our visit.',
        now.subtract(const Duration(minutes: 42)),
      );
  }

  static List<PatientRecord> _patients(DateTime now) {
    LabReport lipid(int id, int days, double ldl, {bool reviewed = false}) =>
        LabReport(
          id: id,
          name: 'Lipid Panel',
          date: addDays(now, -days),
          reviewed: reviewed,
          results: [
            const LabResult('Total cholesterol', 186, 'mg/dL', 0, 199),
            LabResult('LDL', ldl, 'mg/dL', 0, 99),
            const LabResult('HDL', 52, 'mg/dL', 40, 90),
            const LabResult('Triglycerides', 138, 'mg/dL', 0, 149),
          ],
        );
    LabReport a1c(int id, int days, double value, {bool reviewed = false}) =>
        LabReport(
          id: id,
          name: 'HbA1c',
          date: addDays(now, -days),
          reviewed: reviewed,
          results: [
            LabResult('HbA1c', value, '%', 4, 5.6),
            const LabResult('Fasting glucose', 108, 'mg/dL', 70, 99),
          ],
        );
    Prescription medicine(
      int id,
      String name,
      double amount, {
      int refills = 2,
      List<(int, double)> earlier = const [],
      int startedDays = 60,
    }) {
      final item = Medicine.named(name);
      final dose = Dose(amount, item.unit);
      return Prescription(
        id: id,
        medicine: item,
        doses: [
          for (final (days, amount) in earlier)
            DoseChange(addDays(now, -days), Dose(amount, item.unit)),
          DoseChange(addDays(now, -startedDays), dose),
        ],
        frequency: item.frequency,
        route: item.routes.first,
        refills: refills,
        instructions: instructionsFor(item.routes.first, dose, item.frequency),
      );
    }

    List<DataPoint> series(List<double> values, int everyDays) => [
      for (final (i, value) in values.indexed)
        DataPoint(addDays(now, -(values.length - 1 - i) * everyDays), value),
    ];

    return [
      PatientRecord(
        id: 1,
        name: 'Monami Moon',
        birthDate: DateTime(now.year - 35, 1, 1),
        sex: Sex.female,
        message:
            'Hello Dr. Chen, my appetite has settled since the last dose '
            'change and I feel well. I would like to talk about my latest '
            'cholesterol results and the next step of my plan.',
        conditions: const ['Type 2 diabetes'],
        prescriptions: [
          medicine(
            10,
            'Tirzepatide',
            5,
            refills: 4,
            earlier: const [(84, 2.5)],
            startedDays: 42,
          ),
          medicine(11, 'Atorvastatin', 80, startedDays: 200),
          medicine(12, 'Clopidogrel', 75, refills: 0, startedDays: 200),
        ],
        plans: [
          CarePlan(
            title: 'Weight and glucose plan',
            protocol: CarePlan.protocols.first,
            goal: 'HbA1c below 7.0%',
            start: addDays(now, -84),
            end: addDays(now, 84),
          ),
        ],
        labs: [lipid(100, 2, 107), a1c(101, 30, 7.1, reviewed: true)],
        notes: [
          ClinicalNote(
            addDays(now, -28),
            'Tolerating 5 mg well. Mild nausea in the first week only. '
            'Continue and recheck lipids before the next visit.',
          ),
        ],
        vitals: const Vitals(
          heartRate: 72,
          systolic: 118,
          diastolic: 76,
          oxygen: 98,
          glucose: 104,
        ),
        weights: series(const [
          198.6, 197.9, 197.2, 196.0, 195.1, 194.2, 193.4, 192.0, 191.1, //
          189.8, 188.9, 187.7, 186.4, 185.3, 184.0, 182.6, 181.2, 179.9,
          178.0, 176.4, 174.7, 173.0, 171.3, 169.6, 168.4,
        ], 7),
        goalWeight: 155,
        measurements: [
          for (final (name, values) in const [
            ('Waist', [35.6, 34.9, 34.1, 33.2, 32.5]),
            ('Hips', [42.2, 41.8, 41.2, 40.6, 40.2]),
            ('Chest', [39.2, 38.9, 38.6, 38.2, 38.0]),
            ('Thigh', [23.2, 23.0, 22.8, 22.5, 22.4]),
            ('Arm', [13.2, 13.1, 13.0, 12.9, 12.8]),
          ])
            Measurement(name, series(values, 42)),
        ],
        nutrition: NutritionLog(
          targetKcal: 2100,
          targetGrams: const {
            Macro.protein: 150,
            Macro.carbs: 200,
            Macro.fats: 70,
          },
          days: [
            for (final (i, (protein, carbs, fats)) in const [
              (118, 162, 58),
              (124, 170, 61),
              (110, 185, 66),
              (131, 158, 55),
              (122, 149, 60),
              (126, 166, 57),
              (128, 135, 54),
            ].indexed)
              NutritionDay(addDays(now, i - 6), {
                Macro.protein: protein,
                Macro.carbs: carbs,
                Macro.fats: fats,
              }),
          ],
        ),
      ),
      PatientRecord(
        id: 2,
        name: 'Daniel Brooks',
        birthDate: DateTime(now.year - 48, 1, 1),
        sex: Sex.male,
        message:
            'I have had some nausea on the day after my injection and want to '
            'know what I can do about it.',
        conditions: const ['Obesity', 'Hypertension'],
        allergies: const ['Penicillin'],
        prescriptions: [
          medicine(20, 'Semaglutide', 0.5, startedDays: 30),
          medicine(21, 'Lisinopril', 10, startedDays: 300),
        ],
        labs: [a1c(200, 4, 5.9)],
        vitals: const Vitals(
          heartRate: 78,
          systolic: 134,
          diastolic: 84,
          oxygen: 97,
          glucose: 98,
        ),
        weights: series(const [
          241.0, 240.2, 238.8, 237.5, 236.1, 235.0, 233.9, 232.4, //
        ], 7),
        goalWeight: 200,
      ),
      PatientRecord(
        id: 3,
        name: 'Aisha Rahman',
        birthDate: DateTime(now.year - 41, 1, 1),
        sex: Sex.female,
        message: 'My home blood pressure readings are lower this month.',
        conditions: const ['Hypertension'],
        allergies: const ['Metformin'],
        prescriptions: [
          medicine(31, 'Lisinopril', 20, refills: 0, startedDays: 180),
        ],
        labs: [lipid(300, 5, 92)],
        vitals: const Vitals(
          heartRate: 68,
          systolic: 122,
          diastolic: 78,
          oxygen: 99,
          glucose: 88,
        ),
      ),
      PatientRecord(
        id: 4,
        name: 'Marcus Lee',
        birthDate: DateTime(now.year - 52, 1, 1),
        sex: Sex.male,
        message: 'I would like to review my plan for the next three months.',
        conditions: const ['Type 2 diabetes'],
        prescriptions: [medicine(40, 'Metformin', 500, startedDays: 400)],
        labs: [a1c(400, 6, 6.8)],
      ),
      PatientRecord(
        id: 5,
        name: 'Elena Petrova',
        birthDate: DateTime(now.year - 29, 1, 1),
        sex: Sex.female,
        message: 'I am almost out of my thyroid medicine.',
        conditions: const ['Hypothyroidism'],
        prescriptions: [
          medicine(51, 'Levothyroxine', 75, refills: 0, startedDays: 365),
        ],
      ),
      PatientRecord(
        id: 6,
        name: 'James Carter',
        birthDate: DateTime(now.year - 38, 1, 1),
        sex: Sex.male,
        message: 'I am new here and interested in weight management.',
        conditions: const ['Obesity'],
      ),
    ];
  }
}
