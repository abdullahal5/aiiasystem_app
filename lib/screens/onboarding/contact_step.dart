import 'package:flutter/material.dart';

import '../../models/emergency_contact.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/field_card.dart';
import '../../widgets/picker_field.dart';

class ContactStep extends StatelessWidget {
  const ContactStep({
    super.key,
    required this.contact,
    required this.onChanged,
  });

  final EmergencyContact contact;
  final ValueChanged<EmergencyContact> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 16,
      children: [
        AppTextField(
          label: 'Full name',
          hint: 'Elena Rivera',
          variant: FieldVariant.strong,
          initialValue: contact.name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onChanged: (name) => onChanged(contact.copyWith(name: name)),
        ),
        PickerField<String>(
          label: 'Relationship',
          options: EmergencyContact.relationships,
          labelOf: (relationship) => relationship,
          value: contact.relationship,
          onChanged: (relationship) =>
              onChanged(contact.copyWith(relationship: relationship)),
        ),
        AppTextField(
          label: 'Emergency phone',
          hint: '+1 (555) 234-8901',
          variant: FieldVariant.strong,
          initialValue: contact.phone,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          onChanged: (phone) => onChanged(contact.copyWith(phone: phone)),
        ),
      ],
    );
  }
}
