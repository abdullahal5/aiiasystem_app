enum UnitSystem {
  imperial('lb / in', weightUnit: 'lb', kgPerUnit: 0.45359237, cmPerUnit: 2.54),
  metric('kg / cm', weightUnit: 'kg', kgPerUnit: 1, cmPerUnit: 1);

  const UnitSystem(
    this.label, {
    required this.weightUnit,
    required this.kgPerUnit,
    required this.cmPerUnit,
  });

  final String label;
  final String weightUnit;
  final double kgPerUnit;
  final double cmPerUnit;

  double weightFromKg(double kg) => kg / kgPerUnit;
  double weightToKg(double value) => value * kgPerUnit;

  /// Whole inches or centimetres.
  int heightFromCm(double cm) => (cm / cmPerUnit).round();
  double heightToCm(int value) => value * cmPerUnit;

  String formatHeight(int value) => switch (this) {
    imperial => '${value ~/ 12}′ ${value % 12}″',
    metric => '$value cm',
  };
}

/// Stored in metric, so switching units never changes the real values.
class BodyMetrics {
  const BodyMetrics({
    this.units = UnitSystem.imperial,
    this.heightCm = 67 * 2.54,
    this.currentKg = 168.4 * 0.45359237,
    this.targetKg = 155 * 0.45359237,
  });

  final UnitSystem units;
  final double heightCm;
  final double currentKg;
  final double targetKg;

  static const minHeightCm = 120.0;
  static const maxHeightCm = 230.0;
  static const minKg = 30.0;
  static const maxKg = 300.0;

  BodyMetrics copyWith({
    UnitSystem? units,
    double? heightCm,
    double? currentKg,
    double? targetKg,
  }) => BodyMetrics(
    units: units ?? this.units,
    heightCm: (heightCm ?? this.heightCm).clamp(minHeightCm, maxHeightCm),
    currentKg: (currentKg ?? this.currentKg).clamp(minKg, maxKg),
    targetKg: (targetKg ?? this.targetKg).clamp(minKg, maxKg),
  );

  /// Moves a height by [steps] whole inches or centimetres.
  double stepHeight(int steps) =>
      units.heightToCm(units.heightFromCm(heightCm) + steps);

  /// Moves a weight by [steps] half units, starting from the displayed value.
  double stepWeight(double kg, int steps) {
    final shown = double.parse(formatWeight(kg));
    return units.weightToKg(shown + steps * 0.5);
  }

  String formatWeight(double kg) => units.weightFromKg(kg).toStringAsFixed(1);
}
