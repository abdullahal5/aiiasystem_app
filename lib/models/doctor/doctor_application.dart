import '../../utils/dates.dart';

/// Whole years between a birth date and today.
int ageOn(DateTime birthDate, DateTime today) {
  final hadBirthday =
      today.month > birthDate.month ||
      (today.month == birthDate.month && today.day >= birthDate.day);
  return today.year - birthDate.year - (hadBirthday ? 0 : 1);
}

enum Specialty {
  endocrinology('Endocrinology'),
  internalMedicine('Internal medicine'),
  familyMedicine('Family medicine'),
  obesityMedicine('Obesity medicine'),
  sportsMedicine('Sports medicine'),
  cardiology('Cardiology'),
  other('Other');

  const Specialty(this.label);

  final String label;
}

enum MedicalDegree {
  md('MD'),
  doctorOfOsteopathy('DO'),
  mbbs('MBBS'),
  other('Other');

  const MedicalDegree(this.label);

  final String label;
}

class ProfessionalInfo {
  const ProfessionalInfo({
    this.name = '',
    this.birthDate,
    this.specialty,
    this.years = 5,
    this.degree,
    this.additional = '',
  });

  /// A doctor cannot have finished medical school before this age.
  static const minAge = 22;

  final String name;
  final DateTime? birthDate;
  final Specialty? specialty;
  final int years;
  final MedicalDegree? degree;

  /// Optional extra degree or fellowship.
  final String additional;

  String? issue(DateTime today) {
    final born = birthDate;
    if (name.trim().isEmpty) return 'Enter your full name';
    if (born == null) return 'Select your date of birth';
    final age = ageOn(born, today);
    if (age < minAge) return 'Check your date of birth';
    if (specialty == null) return 'Select your specialization';
    if (years > age - minAge) return 'Check your years of experience';
    if (degree == null) return 'Select your medical degree';
    return null;
  }

  ProfessionalInfo copyWith({
    String? name,
    DateTime? birthDate,
    Specialty? specialty,
    int? years,
    MedicalDegree? degree,
    String? additional,
  }) => ProfessionalInfo(
    name: name ?? this.name,
    birthDate: birthDate ?? this.birthDate,
    specialty: specialty ?? this.specialty,
    years: years ?? this.years,
    degree: degree ?? this.degree,
    additional: additional ?? this.additional,
  );
}

class LicenseInfo {
  const LicenseInfo({
    this.number = '',
    this.authority,
    this.issued,
    this.expires,
    this.registration = '',
  });

  static const authorities = [
    'State Medical Board (US)',
    'General Medical Council (UK)',
    'Medical Council of Canada',
    'Medical Board of Australia',
    'Bangladesh Medical & Dental Council',
    'Other',
  ];

  final String number;
  final String? authority;
  final DateTime? issued;
  final DateTime? expires;
  final String registration;

  String? issue(DateTime today) {
    final issued = this.issued;
    final expires = this.expires;
    if (number.trim().isEmpty) return 'Enter your license number';
    if (authority == null) return 'Select the issuing authority';
    if (issued == null) return 'Select the issue date';
    if (issued.isAfter(today)) return 'The issue date cannot be in the future';
    if (expires == null) return 'Select the expiry date';
    if (!dateOnly(expires).isAfter(dateOnly(today))) {
      return 'This license has expired';
    }
    if (registration.trim().isEmpty) return 'Enter your registration number';
    return null;
  }

  LicenseInfo copyWith({
    String? number,
    String? authority,
    DateTime? issued,
    DateTime? expires,
    String? registration,
  }) => LicenseInfo(
    number: number ?? this.number,
    authority: authority ?? this.authority,
    issued: issued ?? this.issued,
    expires: expires ?? this.expires,
    registration: registration ?? this.registration,
  );
}

enum DoctorDocument {
  license('Medical License', 'Front and back'),
  registration('Medical Registration', 'Front and back'),
  degree('Medical Degree Certificate', 'Front and back'),
  additional('Additional Qualification', 'Optional', required: false);

  const DoctorDocument(this.label, this.hint, {this.required = true});

  final String label;
  final String hint;
  final bool required;
}

/// File names by document. A document can have several pages.
class DoctorDocuments {
  const DoctorDocuments([this.files = const {}]);

  final Map<DoctorDocument, List<String>> files;

  List<String> of(DoctorDocument document) => files[document] ?? const [];

  DoctorDocuments add(DoctorDocument document, String path) => DoctorDocuments({
    ...files,
    document: [...of(document), path],
  });

  DoctorDocuments clear(DoctorDocument document) =>
      DoctorDocuments({...files}..remove(document));

  String? get issue {
    for (final document in DoctorDocument.values) {
      if (document.required && of(document).isEmpty) {
        return 'Upload your ${document.label.toLowerCase()}';
      }
    }
    return null;
  }
}

enum PracticeKind {
  clinic('Clinic'),
  hospital('Hospital');

  const PracticeKind(this.label);

  final String label;
}

/// A place where the doctor works.
class Practice {
  const Practice({
    this.kind = PracticeKind.clinic,
    this.name = '',
    this.department = '',
    this.address = '',
    this.phone = '',
  });

  final PracticeKind kind;
  final String name;

  /// Clinics often have none.
  final String department;
  final String address;
  final String phone;

  String? get issue {
    if (name.trim().isEmpty) {
      return 'Enter the ${kind.label.toLowerCase()} name';
    }
    if (kind == PracticeKind.hospital && department.trim().isEmpty) {
      return 'Enter your department';
    }
    if (address.trim().isEmpty) return 'Enter the address';
    if (phone.replaceAll(RegExp(r'\D'), '').length < 7) {
      return 'Enter a contact number';
    }
    return null;
  }

  Practice copyWith({
    PracticeKind? kind,
    String? name,
    String? department,
    String? address,
    String? phone,
  }) => Practice(
    kind: kind ?? this.kind,
    name: name ?? this.name,
    department: department ?? this.department,
    address: address ?? this.address,
    phone: phone ?? this.phone,
  );
}

/// Everything a doctor submits for verification.
class DoctorApplication {
  const DoctorApplication({
    this.professional = const ProfessionalInfo(),
    this.license = const LicenseInfo(),
    this.documents = const DoctorDocuments(),
    this.practice = const Practice(),
    this.otherPractices = const [],
    this.photoPath,
    this.introduction = '',
  });

  static const maxIntroduction = 300;

  final ProfessionalInfo professional;
  final LicenseInfo license;
  final DoctorDocuments documents;
  final Practice practice;
  final List<Practice> otherPractices;
  final String? photoPath;
  final String introduction;

  String? get introductionIssue =>
      introduction.trim().isEmpty ? 'Write a short introduction' : null;

  DoctorApplication copyWith({
    ProfessionalInfo? professional,
    LicenseInfo? license,
    DoctorDocuments? documents,
    Practice? practice,
    List<Practice>? otherPractices,
    String? introduction,
  }) => DoctorApplication(
    professional: professional ?? this.professional,
    license: license ?? this.license,
    documents: documents ?? this.documents,
    practice: practice ?? this.practice,
    otherPractices: otherPractices ?? this.otherPractices,
    photoPath: photoPath,
    introduction: introduction ?? this.introduction,
  );

  /// Null removes the photo.
  DoctorApplication withPhoto(String? path) => DoctorApplication(
    professional: professional,
    license: license,
    documents: documents,
    practice: practice,
    otherPractices: otherPractices,
    photoPath: path,
    introduction: introduction,
  );
}

enum VerificationStatus { notSubmitted, inReview, approved }
