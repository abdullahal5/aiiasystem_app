import 'package:flutter/material.dart';

import '../../../models/body_side.dart';
import '../../../models/doctor/health_data.dart';
import '../../../models/doctor/patient_record.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../utils/numbers.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_sheet.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/panel_card.dart';
import '../../../widgets/segmented_toggle.dart';
import '../../../widgets/status_pill.dart';
import '../../../widgets/trend_chart.dart';
import '../widgets/level_pill.dart';
import 'nutrition_card.dart';

List<TrendPoint> _trend(Iterable<DataPoint> points) => [
  for (final point in points) (date: point.date, value: point.value),
];

String _signed(double value) =>
    '${value > 0
        ? '+'
        : value < 0
        ? '−'
        : ''}'
    '${value.abs().toStringAsFixed(1)}';

/// Health readings the patient has shared.
class ChartTab extends StatelessWidget {
  const ChartTab({super.key, required this.patient});

  final PatientRecord patient;

  @override
  Widget build(BuildContext context) {
    final sections = [
      if (patient.vitals case final vitals?)
        _Section('Latest health readings', _VitalsGrid(vitals)),
      if (patient.weights.length > 1) WeightCard(patient: patient),
      if (patient.weights.length > 8)
        _Section('Body', _BodyComparison(patient.weights)),
      if (patient.measurements.isNotEmpty)
        _Section('Measurements', _Measurements(patient.measurements)),
      if (patient.nutrition case final log? when log.days.isNotEmpty)
        _Section('Nutrition and food', NutritionCard(log: log)),
    ];
    if (sections.isEmpty) {
      return EmptyState(
        icon: Icons.monitor_heart_outlined,
        title: 'No readings yet',
        message:
            'Vitals, weight and nutrition appear here once ${patient.name} '
            'shares them.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: sections,
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.child);

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Semantics(header: true, child: Text(title, style: AppText.sectionTitle)),
      child,
    ],
  );
}

class _VitalsGrid extends StatelessWidget {
  const _VitalsGrid(this.vitals);

  final Vitals vitals;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _VitalCard(
        icon: Icons.favorite_outline_rounded,
        label: 'Heart Rate',
        value: '${vitals.heartRate}',
        unit: 'bpm',
        level: vitals.heartRateLevel,
      ),
      _VitalCard(
        icon: Icons.bloodtype_outlined,
        label: 'Blood Pressure',
        value: '${vitals.systolic}/${vitals.diastolic}',
        unit: 'mmHg',
        level: vitals.pressureLevel,
      ),
      _VitalCard(
        icon: Icons.air_rounded,
        label: 'Oxygen',
        value: '${vitals.oxygen}',
        unit: '%',
        level: vitals.oxygenLevel,
      ),
      _VitalCard(
        icon: Icons.water_drop_outlined,
        label: 'Fasting Glucose',
        value: '${vitals.glucose}',
        unit: 'mg/dL',
        level: vitals.glucoseLevel,
      ),
    ];
    return Column(
      spacing: 12,
      children: [
        for (var i = 0; i < cards.length; i += 2)
          Row(
            spacing: 12,
            children: [
              Expanded(child: cards[i]),
              Expanded(child: cards[i + 1]),
            ],
          ),
      ],
    );
  }
}

class _VitalCard extends StatelessWidget {
  const _VitalCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.level,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final VitalLevel level;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              spacing: 5,
              children: [
                Icon(icon, size: 17, color: AppColors.primary),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(label, style: AppText.small),
                  ),
                ),
              ],
            ),
            FittedBox(
              child: Text.rich(
                TextSpan(
                  text: value,
                  children: [TextSpan(text: ' $unit', style: AppText.caption)],
                ),
                style: AppText.fieldValue,
              ),
            ),
            LevelPill(level),
          ],
        ),
      ),
    );
  }
}

enum _Range {
  week('1W', 7),
  month('1M', 31),
  quarter('3M', 92),
  all('All', null);

  const _Range(this.label, this.days);

  final String label;
  final int? days;
}

class WeightCard extends StatefulWidget {
  const WeightCard({super.key, required this.patient});

  final PatientRecord patient;

  @override
  State<WeightCard> createState() => _WeightCardState();
}

class _WeightCardState extends State<WeightCard> {
  _Range _range = _Range.quarter;

  @override
  Widget build(BuildContext context) {
    final weights = widget.patient.weights;
    final last = weights.last;
    List<DataPoint> within(int days) => weights
        .where((point) => daysBetween(point.date, last.date) <= days)
        .toList();
    final week = last.value - within(7).first.value;
    var shown = switch (_range.days) {
      null => weights,
      final days => within(days),
    };
    // One reading makes no line, so the one before it is added.
    if (shown.length < 2) shown = weights.sublist(weights.length - 2);
    return AppCard(
      radius: 20,
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          SectionLabel(
            'Weight trend',
            trailing: StatusPill(
              label: week == 0
                  ? 'No change this week'
                  : '${week < 0 ? 'Down' : 'Up'} '
                        '${formatNumber(week.abs(), decimals: 1)} lb this week',
            ),
          ),
          TrendChart(
            points: _trend(shown),
            unit: 'lb',
            goal: widget.patient.goalWeight,
            markers: [
              for (final item in widget.patient.active)
                if (item.medicine.group == 'GLP-1')
                  for (final change in item.doses)
                    (date: change.date, label: '${change.dose.label} started'),
            ],
          ),
          SegmentedToggle<_Range>(
            options: _Range.values,
            labelOf: (range) => range.label,
            value: _range,
            onChanged: (range) => setState(() => _range = range),
          ),
        ],
      ),
    );
  }
}

/// Two check-ins next to each other. Photos fill the tiles once shared.
class _BodyComparison extends StatelessWidget {
  const _BodyComparison(this.weights);

  final List<DataPoint> weights;

  void _open(BuildContext context, DataPoint point) => showAppSheet<void>(
    context,
    eyebrow: 'Body check-in',
    title: formatDate(point.date),
    builder: (_) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          _tiles(labeled: true),
          Text(
            'No photos were shared for this check-in.',
            textAlign: TextAlign.center,
            style: AppText.body,
          ),
        ],
      ),
    ),
  );

  static Widget _tiles({bool labeled = false}) => GridView.count(
    crossAxisCount: 2,
    mainAxisSpacing: 8,
    crossAxisSpacing: 8,
    shrinkWrap: true,
    padding: EdgeInsets.zero,
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (final side in BodySide.values)
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.backgroundCool,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.accessibility_new_rounded,
                size: labeled ? 48 : 30,
                color: AppColors.primaryDisabled,
              ),
              if (labeled) Text(side.label, style: AppText.small),
            ],
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        for (final point in [weights[weights.length - 9], weights.last])
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.all(10),
              onTap: () => _open(context, point),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(child: _tiles()),
                  const SizedBox(height: 10),
                  Text(
                    '${formatMonthDay(point.date)}, ${point.date.year}',
                    style: AppText.small.copyWith(color: AppColors.muted),
                  ),
                  Text(
                    '${formatNumber(point.value, decimals: 1)} lb',
                    style: AppText.fieldValueSmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Measurements extends StatelessWidget {
  const _Measurements(this.items);

  final List<Measurement> items;

  void _open(BuildContext context, Measurement item) => showAppSheet<void>(
    context,
    eyebrow: 'Measurement',
    title: item.name,
    builder: (_) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: AppCard(
        radius: 20,
        child: TrendChart(points: _trend(item.history), unit: 'in'),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        for (final item in items)
          AppCard(
            onTap: () => _open(context, item),
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            child: Row(
              spacing: 8,
              children: [
                Expanded(child: Text(item.name, style: AppText.itemTitle)),
                Text(
                  '${item.latest.toStringAsFixed(1)} in',
                  style: AppText.fieldValueSmall,
                ),
                Text(
                  '${_signed(item.change)} in since start',
                  style: AppText.small.copyWith(color: AppColors.primary),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
