import '../utils/dates.dart';

class ClockTime implements Comparable<ClockTime> {
  const ClockTime(this.hour, this.minute);

  final int hour;
  final int minute;

  String get label => formatTime(hour, minute);

  DateTime on(DateTime day) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  @override
  int compareTo(ClockTime other) =>
      (hour * 60 + minute).compareTo(other.hour * 60 + other.minute);

  @override
  bool operator ==(Object other) =>
      other is ClockTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}

enum LeadTime {
  atTime('At time'),
  fifteenMinutes('15 min before'),
  oneHour('1 hour before');

  const LeadTime(this.label);

  final String label;
}

class ReminderSettings {
  const ReminderSettings({
    this.times = const [],
    this.lead = LeadTime.atTime,
    this.followUp = true,
  });

  /// Dose times. Each one is a full dose.
  final List<ClockTime> times;
  final LeadTime lead;
  final bool followUp;

  static const presets = [
    ClockTime(7, 0),
    ClockTime(9, 0),
    ClockTime(12, 0),
    ClockTime(20, 0),
  ];

  String? get issue => times.isEmpty ? 'Choose a dose time' : null;

  String get summary =>
      '${times.map((t) => t.label).join(', ')} · ${lead.label}';

  /// Adds or removes a time. Without [allowMultiple] it replaces the selection.
  ReminderSettings toggleTime(ClockTime time, {required bool allowMultiple}) {
    if (times.contains(time)) {
      return copyWith(times: [...times]..remove(time));
    }
    return copyWith(times: allowMultiple ? ([...times, time]..sort()) : [time]);
  }

  ReminderSettings copyWith({
    List<ClockTime>? times,
    LeadTime? lead,
    bool? followUp,
  }) => ReminderSettings(
    times: times ?? this.times,
    lead: lead ?? this.lead,
    followUp: followUp ?? this.followUp,
  );
}
