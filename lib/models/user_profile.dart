enum UserRole { patient, doctor }

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.role = UserRole.patient,
  });

  final String name;
  final String email;
  final UserRole role;

  List<String> get _parts =>
      name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();

  /// "Sarah M."
  String get shortName => switch (_parts) {
    [final first, ..., final last] => '$first ${last[0].toUpperCase()}.',
    [final only] => only,
    _ => '',
  };

  String get initials => initialsOf(name);
}

/// "SM" for "Sarah Miller".
String initialsOf(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part[0].toUpperCase())
    .join();
