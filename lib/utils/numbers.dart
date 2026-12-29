/// Up to [decimals] places without trailing zeros: 5, 0.6, 12.5.
String formatNumber(double value, {int decimals = 2}) {
  final text = value.toStringAsFixed(decimals);
  return text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
}

/// Accepts a decimal comma. Returns null for anything that is not a number.
double? parseNumber(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value.isFinite ? value : null;
}

/// 1,640
String formatThousands(int value) => value.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (match) => '${match[1]},',
);
