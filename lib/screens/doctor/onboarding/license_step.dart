import 'package:flutter/material.dart';

import '../../../models/doctor/doctor_application.dart';
import '../../../utils/dates.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/date_field.dart';
import '../../../widgets/picker_field.dart';

class LicenseStep extends StatelessWidget {
  const LicenseStep({
    super.key,
    required this.license,
    required this.today,
    required this.onChanged,
  });

  final LicenseInfo license;
  final DateTime today;
  final ValueChanged<LicenseInfo> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        AppTextField(
          label: 'Medical license number',
          hint: 'MD-123456',
          initialValue: license.number,
          textCapitalization: TextCapitalization.characters,
          onChanged: (value) => onChanged(license.copyWith(number: value)),
        ),
        PickerField<String>(
          label: 'Issuing authority',
          options: LicenseInfo.authorities,
          labelOf: (value) => value,
          value: license.authority,
          onChanged: (value) => onChanged(license.copyWith(authority: value)),
        ),
        DateField(
          label: 'Issue date',
          semanticLabel: 'Issue date',
          value: license.issued,
          firstDate: DateTime(today.year - 60),
          lastDate: today,
          initialDate: today,
          onChanged: (date) => onChanged(license.copyWith(issued: date)),
        ),
        DateField(
          label: 'Expiry date',
          semanticLabel: 'Expiry date',
          value: license.expires,
          firstDate: addDays(dateOnly(today), 1),
          lastDate: DateTime(today.year + 30),
          initialDate: DateTime(today.year + 1, today.month, today.day),
          onChanged: (date) => onChanged(license.copyWith(expires: date)),
        ),
        AppTextField(
          label: 'Registration number',
          hint: 'REG-12345',
          initialValue: license.registration,
          textCapitalization: TextCapitalization.characters,
          onChanged: (value) =>
              onChanged(license.copyWith(registration: value)),
        ),
      ],
    );
  }
}
