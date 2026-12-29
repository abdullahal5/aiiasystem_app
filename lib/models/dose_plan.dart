import 'dose.dart';

class DoseStep {
  const DoseStep({this.amount, this.weeks = 4});

  final double? amount;
  final int? weeks;
}

/// The current dose, optionally followed by titration steps. The first step is
/// always the current dose, and the last dose continues once steps run out.
class DosePlan {
  const DosePlan({this.unit = DoseUnit.mg, this.steps = const [DoseStep()]});

  final DoseUnit unit;
  final List<DoseStep> steps;

  double? get currentAmount => steps.first.amount;
  bool get hasTitration => steps.length > 1;

  String? get issue {
    if ((currentAmount ?? 0) <= 0) return 'Enter your current dose';
    if (!hasTitration) return null;
    for (final (i, step) in steps.indexed) {
      if ((step.amount ?? 0) <= 0) return 'Enter the dose for step ${i + 1}';
      if ((step.weeks ?? 0) <= 0) return 'Enter the weeks for step ${i + 1}';
    }
    return null;
  }

  /// Dose for a week, counting from 0.
  Dose doseInWeek(int week) {
    var end = 0;
    for (final step in steps) {
      end += step.weeks ?? 0;
      if (week < end) return Dose(step.amount!, unit);
    }
    return Dose(steps.last.amount!, unit);
  }

  Iterable<Dose> get allDoses => steps.map((s) => Dose(s.amount!, unit));

  /// First and last week of a step, counting from 1.
  (int, int) weeksOf(int index) {
    final before = steps
        .take(index)
        .fold(0, (total, step) => total + (step.weeks ?? 0));
    return (before + 1, before + (steps[index].weeks ?? 0));
  }

  String get summary {
    final current = Dose(currentAmount!, unit).label;
    return hasTitration
        ? '$current · ${steps.length} titration steps'
        : current;
  }

  DosePlan withUnit(DoseUnit unit) => DosePlan(unit: unit, steps: steps);

  DosePlan withAmount(int index, double? amount) =>
      _replace(index, DoseStep(amount: amount, weeks: steps[index].weeks));

  DosePlan withWeeks(int index, int? weeks) =>
      _replace(index, DoseStep(amount: steps[index].amount, weeks: weeks));

  DosePlan addStep() =>
      DosePlan(unit: unit, steps: [...steps, const DoseStep()]);

  DosePlan removeStep(int index) => steps.length == 1
      ? this
      : DosePlan(unit: unit, steps: [...steps]..removeAt(index));

  DosePlan _replace(int index, DoseStep step) =>
      DosePlan(unit: unit, steps: [...steps]..[index] = step);
}
