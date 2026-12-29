import '../utils/numbers.dart';

enum DoseUnit {
  mg('mg'),
  mcg('mcg'),
  ml('mL'),
  units('units');

  const DoseUnit(this.label);

  final String label;
}

class Dose {
  const Dose(this.amount, this.unit);

  final double amount;
  final DoseUnit unit;

  String get label => '${formatNumber(amount, decimals: 3)} ${unit.label}';
}
