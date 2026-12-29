import 'dose.dart';

/// Markings on a U-100 insulin syringe.
const unitsPerMl = 100;

/// What to draw for one dose from a given vial.
class DrawResult {
  const DrawResult({
    required this.concentration,
    required this.volumeMl,
    required this.dosesPerVial,
  });

  /// mg per mL.
  final double concentration;
  final double volumeMl;
  final int dosesPerVial;

  double get units => volumeMl * unitsPerMl;
}

/// A vial of solution: drug amount and total liquid.
class Vial {
  const Vial({
    required this.drugMg,
    required this.volumeMl,
    this.reconstitutedOn,
    this.number = 1,
  }) : assert(drugMg > 0),
       assert(volumeMl > 0);

  final double drugMg;
  final double volumeMl;

  /// Null for vials that come already mixed.
  final DateTime? reconstitutedOn;
  final int number;

  double get concentration => drugMg / volumeMl;

  DrawResult draw(Dose dose) {
    final volume = switch (dose.unit) {
      DoseUnit.mg => dose.amount / concentration,
      DoseUnit.mcg => dose.amount / 1000 / concentration,
      DoseUnit.ml => dose.amount,
      DoseUnit.units => dose.amount / unitsPerMl,
    };
    return DrawResult(
      concentration: concentration,
      volumeMl: volume,
      dosesPerVial: wholeDoses(volumeMl, volume),
    );
  }

  /// Complete doses in [available] mL. The margin absorbs rounding, so that
  /// 2 mL at 0.4 mL is 5 doses and not 4.
  static int wholeDoses(double available, double perDose) =>
      perDose <= 0 ? 0 : (available / perDose + 1e-6).floor();
}

enum SyringeSize {
  small(30, '0.3 mL · 30 U'),
  medium(50, '0.5 mL · 50 U'),
  large(100, '1 mL · 100 U');

  const SyringeSize(this.capacityUnits, this.label);

  final int capacityUnits;
  final String label;

  bool holds(double units) => units <= capacityUnits + 1e-6;
}
