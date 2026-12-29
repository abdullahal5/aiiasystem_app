import 'package:flutter/material.dart';

import '../../models/compound.dart';
import '../../models/dose.dart';
import '../../models/protocol.dart';
import '../../models/vial.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/dates.dart';
import '../../utils/numbers.dart';
import '../../widgets/dark_panel.dart';
import '../../widgets/date_field.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/number_field.dart';

class VialStep extends StatelessWidget {
  const VialStep({
    super.key,
    required this.today,
    required this.form,
    required this.dose,
    required this.vial,
    required this.onChanged,
    required this.onOpenCalculator,
  });

  final DateTime today;
  final SupplyForm form;
  final Dose dose;
  final VialInput vial;
  final ValueChanged<VialInput> onChanged;
  final VoidCallback onOpenCalculator;

  @override
  Widget build(BuildContext context) {
    final isPowder = form == SupplyForm.powder;
    final amountLabel = isPowder ? 'Vial powder amount' : 'Total drug in vial';
    final volumeLabel = isPowder
        ? 'Bacteriostatic water added'
        : 'Total liquid in vial';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        LabeledField(
          label: amountLabel,
          child: NumberField(
            semanticLabel: amountLabel,
            value: vial.drugMg,
            suffix: 'mg',
            onChanged: (value) => onChanged(vial.withDrug(value)),
          ),
        ),
        LabeledField(
          label: volumeLabel,
          helper: isPowder
              ? 'Bacteriostatic water is used to mix the powder.'
              : 'Both values are printed on the vial label.',
          child: NumberField(
            semanticLabel: volumeLabel,
            value: vial.volumeMl,
            suffix: 'mL',
            onChanged: (value) => onChanged(vial.withVolume(value)),
          ),
        ),
        if (isPowder)
          LabeledField(
            label: 'Reconstitution date',
            child: DateField(
              semanticLabel: 'Reconstitution date',
              value: vial.reconstitutedOn,
              placeholder: 'When was it mixed?',
              firstDate: addDays(today, -90),
              lastDate: today,
              initialDate: today,
              onChanged: (value) => onChanged(vial.withDate(value)),
            ),
          ),
        _LiveResults(
          dose: dose,
          result: vial.toVial()?.draw(dose),
          onOpenCalculator: isPowder ? onOpenCalculator : null,
        ),
        const InfoBanner.calculationSupport(),
      ],
    );
  }
}

class _LiveResults extends StatelessWidget {
  const _LiveResults({
    required this.dose,
    required this.result,
    required this.onOpenCalculator,
  });

  final Dose dose;
  final DrawResult? result;
  final VoidCallback? onOpenCalculator;

  @override
  Widget build(BuildContext context) {
    final result = this.result;
    final stats = [
      (
        'Concentration',
        result == null
            ? '–'
            : '${formatNumber(result.concentration, decimals: 1)} mg/mL',
      ),
      (
        'Draw volume',
        result == null ? '–' : '${result.volumeMl.toStringAsFixed(2)} mL',
      ),
      (
        'Syringe units',
        result == null
            ? '–'
            : '${formatNumber(result.units, decimals: 1)} units',
      ),
    ];
    return DarkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'LIVE RESULTS FOR ${dose.label}',
            style: AppText.fieldLabelStrong.copyWith(
              color: AppColors.accentLight,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 8,
            children: [
              for (final (label, value) in stats)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 5,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: AppText.caption.copyWith(
                            color: AppColors.onNightMuted,
                          ),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          style: AppText.fieldValueSmall.copyWith(
                            color: AppColors.surface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (onOpenCalculator != null) ...[
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: onOpenCalculator,
              icon: const Icon(Icons.calculate_outlined, size: 20),
              label: const Text('Open calculator'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.surface,
                textStyle: AppText.button,
                minimumSize: const Size.fromHeight(46),
                backgroundColor: AppColors.surface.withValues(alpha: 0.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: AppColors.surface.withValues(alpha: 0.12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
