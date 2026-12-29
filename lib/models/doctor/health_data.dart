/// One measured value on a day.
class DataPoint {
  const DataPoint(this.date, this.value);

  final DateTime date;
  final double value;
}

enum VitalLevel {
  low('Low'),
  normal('Normal'),
  high('High');

  const VitalLevel(this.label);

  final String label;

  static VitalLevel of(num value, num low, num high) => value < low
      ? VitalLevel.low
      : value > high
      ? VitalLevel.high
      : VitalLevel.normal;
}

/// The latest readings.
class Vitals {
  const Vitals({
    required this.heartRate,
    required this.systolic,
    required this.diastolic,
    required this.oxygen,
    required this.glucose,
  });

  final int heartRate;
  final int systolic;
  final int diastolic;
  final int oxygen;
  final int glucose;

  // General adult resting ranges, used only to label a reading.
  VitalLevel get heartRateLevel => VitalLevel.of(heartRate, 60, 100);
  VitalLevel get oxygenLevel => VitalLevel.of(oxygen, 95, 100);
  VitalLevel get glucoseLevel => VitalLevel.of(glucose, 70, 99);
  VitalLevel get pressureLevel {
    if (systolic >= 130 || diastolic >= 80) return VitalLevel.high;
    if (systolic < 90 || diastolic < 60) return VitalLevel.low;
    return VitalLevel.normal;
  }
}

/// Body measurement in inches, oldest first.
class Measurement {
  const Measurement(this.name, this.history);

  final String name;
  final List<DataPoint> history;

  double get latest => history.last.value;
  double get change => latest - history.first.value;
}

enum Macro {
  protein('Protein', 4),
  carbs('Carbs', 4),
  fats('Fats', 9);

  const Macro(this.label, this.kcalPerGram);

  final String label;
  final int kcalPerGram;
}

/// What was eaten on one day, in grams.
class NutritionDay {
  const NutritionDay(this.date, this.grams);

  final DateTime date;
  final Map<Macro, int> grams;

  int get kcal => grams.entries.fold(
    0,
    (total, entry) => total + entry.key.kcalPerGram * entry.value,
  );

  /// Share of the day's calories, from 0 to 100.
  int percentOf(Macro macro) => kcal == 0
      ? 0
      : ((grams[macro] ?? 0) * macro.kcalPerGram / kcal * 100).round();
}

class NutritionLog {
  const NutritionLog({
    required this.targetKcal,
    required this.targetGrams,
    required this.days,
  });

  final int targetKcal;
  final Map<Macro, int> targetGrams;

  /// Oldest first.
  final List<NutritionDay> days;

  int get averageKcal => days.isEmpty
      ? 0
      : (days.fold(0, (sum, day) => sum + day.kcal) / days.length).round();

  int get daysWithinTarget =>
      days.where((day) => day.kcal <= targetKcal).length;
}

class LabResult {
  const LabResult(this.name, this.value, this.unit, this.low, this.high);

  final String name;
  final double value;
  final String unit;
  final double low;
  final double high;

  VitalLevel get level => VitalLevel.of(value, low, high);
}

class LabReport {
  const LabReport({
    required this.id,
    required this.name,
    required this.date,
    required this.results,
    this.reviewed = false,
  });

  final int id;
  final String name;
  final DateTime date;
  final List<LabResult> results;
  final bool reviewed;

  int get outOfRange =>
      results.where((result) => result.level != VitalLevel.normal).length;

  LabReport withReviewed(bool value) => LabReport(
    id: id,
    name: name,
    date: date,
    results: results,
    reviewed: value,
  );
}
