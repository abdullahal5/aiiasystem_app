import 'dose.dart';
import 'vial.dart';

/// Values typed into the calculator. Powder can be entered in mg or mcg.
class CalculatorInput {
  const CalculatorInput({
    this.powder,
    this.powderUnit = DoseUnit.mg,
    this.waterMl,
    this.dose,
    this.doseUnit = DoseUnit.mg,
    this.syringe = SyringeSize.large,
  });

  factory CalculatorInput.fromVial({
    double? drugMg,
    double? volumeMl,
    Dose? dose,
  }) => CalculatorInput(
    powder: drugMg,
    waterMl: volumeMl,
    dose: dose?.amount,
    doseUnit: dose?.unit ?? DoseUnit.mg,
  );

  final double? powder;
  final DoseUnit powderUnit;
  final double? waterMl;
  final double? dose;
  final DoseUnit doseUnit;
  final SyringeSize syringe;

  double? get powderMg => switch (powder) {
    null => null,
    final value => powderUnit == DoseUnit.mcg ? value / 1000 : value,
  };

  Vial? get vial => (powderMg ?? 0) > 0 && (waterMl ?? 0) > 0
      ? Vial(drugMg: powderMg!, volumeMl: waterMl!)
      : null;

  Dose? get desiredDose => (dose ?? 0) > 0 ? Dose(dose!, doseUnit) : null;

  DrawResult? get result => switch ((vial, desiredDose)) {
    (final vial?, final dose?) => vial.draw(dose),
    _ => null,
  };

  /// Why the result cannot be used, or null.
  String? get issue {
    final result = this.result;
    if (result == null) return 'Enter all values to calculate';
    if (result.dosesPerVial < 1) {
      return 'This dose is larger than the whole vial. Check your values.';
    }
    if (!syringe.holds(result.units)) {
      return syringe == SyringeSize.large
          ? 'This draw does not fit in one 1 mL syringe. Check your values.'
          : 'This draw does not fit in this syringe. Choose a larger size.';
    }
    return null;
  }

  CalculatorInput withPowder(double? value) => _with(powder: () => value);
  CalculatorInput withPowderUnit(DoseUnit value) => _with(powderUnit: value);
  CalculatorInput withWater(double? value) => _with(waterMl: () => value);
  CalculatorInput withDose(double? value) => _with(dose: () => value);
  CalculatorInput withDoseUnit(DoseUnit value) => _with(doseUnit: value);
  CalculatorInput withSyringe(SyringeSize value) => _with(syringe: value);

  CalculatorInput _with({
    double? Function()? powder,
    DoseUnit? powderUnit,
    double? Function()? waterMl,
    double? Function()? dose,
    DoseUnit? doseUnit,
    SyringeSize? syringe,
  }) => CalculatorInput(
    powder: powder == null ? this.powder : powder(),
    powderUnit: powderUnit ?? this.powderUnit,
    waterMl: waterMl == null ? this.waterMl : waterMl(),
    dose: dose == null ? this.dose : dose(),
    doseUnit: doseUnit ?? this.doseUnit,
    syringe: syringe ?? this.syringe,
  );
}
