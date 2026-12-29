import 'package:flutter/material.dart';

import '../../models/compound.dart';
import '../../theme/app_colors.dart';
import '../../widgets/choice_card.dart';
import '../../widgets/field_card.dart';
import '../../widgets/labeled_field.dart';
import '../../theme/app_text.dart';
import 'compound_picker.dart';

class CompoundStep extends StatelessWidget {
  const CompoundStep({
    super.key,
    required this.compound,
    required this.form,
    required this.onCompound,
    required this.onForm,
  });

  final Compound? compound;
  final SupplyForm? form;
  final ValueChanged<Compound> onCompound;
  final ValueChanged<SupplyForm> onForm;

  static IconData _iconOf(SupplyForm form) => switch (form) {
    SupplyForm.pen => Icons.edit_outlined,
    SupplyForm.premixed => Icons.water_drop_outlined,
    SupplyForm.powder => Icons.medication_outlined,
  };

  Future<void> _pick(BuildContext context) async {
    final picked = await showCompoundPicker(context);
    if (picked != null) onCompound(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        FieldCard(
          label: 'Selected compound',
          onTap: () => _pick(context),
          padding: const EdgeInsets.all(15),
          trailing: const Icon(
            Icons.arrow_forward_rounded,
            size: 20,
            color: AppColors.ink,
          ),
          child: Text(
            compound?.name ?? 'Tap to choose',
            style: compound == null
                ? AppText.fieldInput.copyWith(color: AppColors.muted)
                : AppText.fieldValueSmall,
          ),
        ),
        const SizedBox(height: 4),
        const GroupTitle('Form'),
        for (final option in SupplyForm.values)
          ChoiceCard(
            icon: _iconOf(option),
            title: option.title,
            description: option.description,
            selected: option == form,
            onTap: () => onForm(option),
          ),
      ],
    );
  }
}
