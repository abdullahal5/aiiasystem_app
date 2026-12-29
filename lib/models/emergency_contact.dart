class EmergencyContact {
  const EmergencyContact({this.name = '', this.relationship, this.phone = ''});

  final String name;
  final String? relationship;
  final String phone;

  static const relationships = [
    'Spouse',
    'Partner',
    'Parent',
    'Child',
    'Sibling',
    'Friend',
    'Caregiver',
    'Other',
  ];

  String? get issue {
    if (name.trim().isEmpty) return 'Enter your contact’s name';
    if (relationship == null) return 'Select your relationship';
    if (phone.replaceAll(RegExp(r'\D'), '').length < 7) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  EmergencyContact copyWith({
    String? name,
    String? relationship,
    String? phone,
  }) => EmergencyContact(
    name: name ?? this.name,
    relationship: relationship ?? this.relationship,
    phone: phone ?? this.phone,
  );
}
