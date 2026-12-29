import '../utils/dates.dart';

enum Frequency {
  daily('Daily'),
  everyFiveDays('Every 5 days'),
  weekly('Weekly'),
  custom('Custom');

  const Frequency(this.label);

  final String label;
}

enum DurationMode {
  endDate('End date'),
  weeks('Weeks'),
  cycle('Cycle');

  const DurationMode(this.label);

  final String label;
}

enum DosingCycle {
  fiveTwo('5 days on, 2 off', 5, 2),
  sixOne('6 days on, 1 off', 6, 1),
  fourWeeksTwo('4 weeks on, 2 weeks off', 28, 14),
  eightWeeksFour('8 weeks on, 4 weeks off', 56, 28);

  const DosingCycle(this.label, this.daysOn, this.daysOff);

  final String label;
  final int daysOn;
  final int daysOff;
}

/// Decides which calendar days are dose days.
class DoseSchedule {
  const DoseSchedule({
    this.frequency,
    this.weekdays = const {},
    this.start,
    this.mode = DurationMode.endDate,
    this.endDate,
    this.weeks,
    this.cycle,
  });

  final Frequency? frequency;

  /// Dose days for [Frequency.custom], where Monday is 1.
  final Set<int> weekdays;
  final DateTime? start;
  final DurationMode mode;

  /// Optional. Without it the protocol continues until it is stopped.
  final DateTime? endDate;
  final int? weeks;
  final DosingCycle? cycle;

  /// On/off cycles only make sense when dosing every day.
  List<DurationMode> get availableModes => [
    DurationMode.endDate,
    DurationMode.weeks,
    if (frequency == Frequency.daily) DurationMode.cycle,
  ];

  String? get issue {
    if (frequency == null) return 'Choose how often you take it';
    if (frequency == Frequency.custom && weekdays.isEmpty) {
      return 'Choose at least one day';
    }
    if (start == null) return 'Choose a start date';
    switch (mode) {
      case DurationMode.endDate:
        if (endDate != null && endDate!.isBefore(start!)) {
          return 'The end date is before the start date';
        }
      case DurationMode.weeks:
        if ((weeks ?? 0) <= 0) return 'Enter the number of weeks';
      case DurationMode.cycle:
        if (cycle == null) return 'Choose a cycle';
    }
    return null;
  }

  DateTime? get lastDay => switch (mode) {
    DurationMode.endDate => endDate,
    DurationMode.weeks => addDays(start!, weeks! * 7 - 1),
    DurationMode.cycle => null,
  };

  bool isDoseDay(DateTime day) {
    final index = daysBetween(start!, day);
    final last = lastDay;
    if (index < 0 || (last != null && daysBetween(last, day) > 0)) return false;
    return switch (frequency!) {
      Frequency.daily => _isOnDay(index),
      Frequency.everyFiveDays => index % 5 == 0,
      Frequency.weekly => index % 7 == 0,
      Frequency.custom => weekdays.contains(day.weekday),
    };
  }

  bool _isOnDay(int index) {
    final cycle = this.cycle;
    if (mode != DurationMode.cycle || cycle == null) return true;
    return index % (cycle.daysOn + cycle.daysOff) < cycle.daysOn;
  }

  String get summary {
    final days = weekdays.toList()..sort();
    final repeat = switch (frequency!) {
      Frequency.weekly => 'Weekly · ${weekdayName(start!.weekday)}',
      Frequency.custom => days.map(weekdayShort).join(', '),
      _ => frequency!.label,
    };
    final length = switch (mode) {
      DurationMode.endDate =>
        endDate == null ? null : 'until ${formatMonthDay(endDate!)}',
      DurationMode.weeks => '$weeks weeks',
      DurationMode.cycle => cycle!.label,
    };
    return [repeat, ?length].join(' · ');
  }

  DoseSchedule withFrequency(Frequency value) {
    final next = _copy(frequency: value);
    return next.availableModes.contains(mode)
        ? next
        : next._copy(mode: DurationMode.endDate);
  }

  DoseSchedule toggleWeekday(int day) {
    final next = {...weekdays};
    if (!next.remove(day)) next.add(day);
    return _copy(weekdays: next);
  }

  DoseSchedule withStart(DateTime value) => _copy(start: dateOnly(value));
  DoseSchedule withMode(DurationMode value) => _copy(mode: value);
  DoseSchedule withCycle(DosingCycle value) => _copy(cycle: value);

  DoseSchedule withEndDate(DateTime? value) => DoseSchedule(
    frequency: frequency,
    weekdays: weekdays,
    start: start,
    mode: mode,
    endDate: value,
    weeks: weeks,
    cycle: cycle,
  );

  DoseSchedule withWeeks(int? value) => DoseSchedule(
    frequency: frequency,
    weekdays: weekdays,
    start: start,
    mode: mode,
    endDate: endDate,
    weeks: value,
    cycle: cycle,
  );

  DoseSchedule _copy({
    Frequency? frequency,
    Set<int>? weekdays,
    DateTime? start,
    DurationMode? mode,
    DosingCycle? cycle,
  }) => DoseSchedule(
    frequency: frequency ?? this.frequency,
    weekdays: weekdays ?? this.weekdays,
    start: start ?? this.start,
    mode: mode ?? this.mode,
    endDate: endDate,
    weeks: weeks,
    cycle: cycle ?? this.cycle,
  );
}
