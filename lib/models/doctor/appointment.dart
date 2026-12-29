enum VisitKind {
  video('Video'),
  inPerson('In person');

  const VisitKind(this.label);

  final String label;
}

enum VisitStatus {
  scheduled('Upcoming'),
  completed('Completed'),
  cancelled('Cancelled');

  const VisitStatus(this.label);

  final String label;
}

class Appointment {
  const Appointment({
    required this.id,
    required this.patientId,
    required this.start,
    required this.reason,
    this.kind = VisitKind.video,
    this.status = VisitStatus.scheduled,
    this.joined = false,
  });

  static const length = Duration(minutes: 30);

  final int id;
  final int patientId;
  final DateTime start;
  final String reason;
  final VisitKind kind;
  final VisitStatus status;

  /// Whether the doctor has opened the visit.
  final bool joined;

  DateTime get end => start.add(length);

  bool overlaps(DateTime otherStart) =>
      start.isBefore(otherStart.add(length)) && otherStart.isBefore(end);

  /// A visit can only be completed after it has begun.
  bool canComplete(DateTime now) =>
      status == VisitStatus.scheduled && (joined || !now.isBefore(start));

  Appointment copyWith({DateTime? start, VisitStatus? status, bool? joined}) =>
      Appointment(
        id: id,
        patientId: patientId,
        start: start ?? this.start,
        reason: reason,
        kind: kind,
        status: status ?? this.status,
        joined: joined ?? this.joined,
      );
}
