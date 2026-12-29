import 'package:flutter/material.dart';

import '../../models/calculator_input.dart';
import '../../models/dose.dart';
import '../../models/vial.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/numbers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/dark_panel.dart';
import '../../widgets/icon_tile.dart';
import '../../widgets/info_banner.dart';
import 'syringe_diagram.dart';

/// Shows the draw, or explains why there is none yet.
class CalculatorResults extends StatelessWidget {
  const CalculatorResults({super.key, required this.input});

  final CalculatorInput input;

  @override
  Widget build(BuildContext context) {
    final result = input.result;
    if (result == null) return const _EmptyResults();
    final issue = input.issue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (issue != null)
          InfoBanner(
            title: 'Check this draw',
            message: issue,
            tone: BannerTone.warning,
            icon: Icons.warning_amber_rounded,
          )
        else ...[
          _DrawPanel(result: result),
          _SyringeCard(result: result, size: input.syringe),
        ],
        _Stats(result: result),
        _Working(input: input, result: result),
      ],
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 20,
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          const IconTile(icon: Icons.calculate_outlined),
          const SizedBox(height: 12),
          Text('Enter all values to calculate', style: AppText.sectionTitle),
          const SizedBox(height: 4),
          Text(
            'Your draw volume and syringe markings will appear here.',
            textAlign: TextAlign.center,
            style: AppText.small,
          ),
        ],
      ),
    );
  }
}

class _DrawPanel extends StatelessWidget {
  const _DrawPanel({required this.result});

  final DrawResult result;

  @override
  Widget build(BuildContext context) {
    final muted = AppText.small.copyWith(color: AppColors.onNightBody);
    return DarkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR CALCULATED DRAW',
            style: AppText.eyebrow.copyWith(color: AppColors.accentLight),
          ),
          const SizedBox(height: 14),
          Text('Draw syringe to', style: muted),
          Text.rich(
            TextSpan(
              text: formatNumber(result.units, decimals: 1),
              style: AppText.headlineBold.copyWith(
                fontSize: 48,
                height: 1.2,
                color: AppColors.surface,
              ),
              children: [
                TextSpan(
                  text: '  UNITS',
                  style: AppText.eyebrow.copyWith(color: AppColors.accent),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${result.volumeMl.toStringAsFixed(2)} mL on a U-100 syringe',
            style: muted,
          ),
        ],
      ),
    );
  }
}

class _SyringeCard extends StatelessWidget {
  const _SyringeCard({required this.result, required this.size});

  final DrawResult result;
  final SyringeSize size;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 20,
      elevated: true,
      child: Column(
        spacing: 12,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('U-100 SYRINGE', style: AppText.fieldLabelStrong),
              ),
              Text(
                '${formatNumber(result.units, decimals: 1)} unit mark',
                style: AppText.smallStrong,
              ),
            ],
          ),
          SyringeDiagram(units: result.units, size: size),
          Row(
            spacing: 8,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: AppColors.warning,
              ),
              Expanded(
                child: Text(
                  'Units are syringe markings, not mg',
                  style: AppText.small,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.result});

  final DrawResult result;

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('Concentration', '${formatNumber(result.concentration)} mg/mL'),
      ('Volume / dose', '${result.volumeMl.toStringAsFixed(2)} mL'),
      ('Doses / vial', '${result.dosesPerVial}'),
    ];
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      child: Row(
        children: [
          for (final (label, value) in stats)
            Expanded(
              child: MergeSemantics(
                child: Column(
                  spacing: 4,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(label, style: AppText.caption),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(value, style: AppText.fieldValueSmall),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Working extends StatelessWidget {
  const _Working({required this.input, required this.result});

  final CalculatorInput input;
  final DrawResult result;

  List<String> get _lines {
    final mg = formatNumber(input.powderMg!, decimals: 3);
    final water = formatNumber(input.waterMl!);
    final concentration = formatNumber(result.concentration);
    final dose = input.desiredDose!;
    final volume = formatNumber(result.volumeMl, decimals: 3);
    final units = formatNumber(result.units, decimals: 1);
    final doseMg = formatNumber(
      dose.unit == DoseUnit.mcg ? dose.amount / 1000 : dose.amount,
      decimals: 4,
    );
    return [
      'Concentration = mg ÷ mL = $mg ÷ $water = $concentration mg/mL',
      switch (dose.unit) {
        DoseUnit.mg || DoseUnit.mcg =>
          'Volume = dose ÷ concentration = $doseMg ÷ $concentration = '
              '$volume mL',
        DoseUnit.ml => 'Volume = your dose = $volume mL',
        DoseUnit.units =>
          'Volume = units ÷ $unitsPerMl = $units ÷ $unitsPerMl = $volume mL',
      },
      'Units = mL × $unitsPerMl = $volume × $unitsPerMl = $units units',
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text('How we calculated', style: AppText.sectionTitle),
          initiallyExpanded: true,
          iconColor: AppColors.ink,
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, line) in _lines.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('${i + 1}. $line', style: AppText.small),
              ),
          ],
        ),
      ),
    );
  }
}
