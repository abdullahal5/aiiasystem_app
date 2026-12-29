import 'package:flutter/material.dart';

import '../../models/body_metrics.dart';
import '../../widgets/number_sheet.dart';
import '../../widgets/option_sheet.dart';
import '../../widgets/segmented_toggle.dart';
import '../../widgets/stepper_field.dart';

class MetricsStep extends StatelessWidget {
  const MetricsStep({
    super.key,
    required this.metrics,
    required this.onChanged,
  });

  final BodyMetrics metrics;
  final ValueChanged<BodyMetrics> onChanged;

  UnitSystem get _units => metrics.units;

  Future<void> _editHeight(BuildContext context) async {
    final first = _units.heightFromCm(BodyMetrics.minHeightCm);
    final last = _units.heightFromCm(BodyMetrics.maxHeightCm);
    final height = await showOptionSheet<int>(
      context,
      title: 'Height',
      options: [for (var h = first; h <= last; h++) h],
      labelOf: _units.formatHeight,
      selected: _units.heightFromCm(metrics.heightCm),
    );
    if (height != null) {
      onChanged(metrics.copyWith(heightCm: _units.heightToCm(height)));
    }
  }

  Future<void> _editWeight(
    BuildContext context,
    String title,
    double kg,
    BodyMetrics Function(double kg) update,
  ) async {
    final weight = await showNumberSheet(
      context,
      title: title,
      unit: _units.weightUnit,
      initial: metrics.formatWeight(kg),
      min: _units.weightFromKg(BodyMetrics.minKg),
      max: _units.weightFromKg(BodyMetrics.maxKg),
    );
    if (weight != null) onChanged(update(_units.weightToKg(weight)));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        SegmentedToggle<UnitSystem>(
          options: UnitSystem.values,
          labelOf: (units) => units.label,
          value: _units,
          onChanged: (units) => onChanged(metrics.copyWith(units: units)),
        ),
        StepperField(
          label: 'Height',
          value: _units.formatHeight(_units.heightFromCm(metrics.heightCm)),
          onStep: (steps) =>
              onChanged(metrics.copyWith(heightCm: metrics.stepHeight(steps))),
          onEdit: () => _editHeight(context),
        ),
        _weightField(
          context,
          'Current weight',
          metrics.currentKg,
          (kg) => metrics.copyWith(currentKg: kg),
        ),
        _weightField(
          context,
          'Target weight',
          metrics.targetKg,
          (kg) => metrics.copyWith(targetKg: kg),
        ),
      ],
    );
  }

  Widget _weightField(
    BuildContext context,
    String label,
    double kg,
    BodyMetrics Function(double kg) update,
  ) => StepperField(
    label: label,
    value: metrics.formatWeight(kg),
    unit: _units.weightUnit,
    onStep: (steps) => onChanged(update(metrics.stepWeight(kg, steps))),
    onEdit: () => _editWeight(context, label, kg, update),
  );
}
