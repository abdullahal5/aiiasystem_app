import 'package:flutter/foundation.dart';

import '../../models/doctor/appointment.dart';
import '../../utils/dates.dart';

/// The doctor's calendar.
class AppointmentStore extends ChangeNotifier {
  AppointmentStore({required this.now});

  static const openingHour = 8;
  static const closingHour = 18;

  final DateTime Function() now;
  final _items = <Appointment>[];
  int _nextId = 1;

  Appointment? byId(int id) => _items.where((a) => a.id == id).firstOrNull;

  /// Visits that still have to happen or be completed, soonest first.
  List<Appointment> get upcoming =>
      _sorted(_items.where((a) => a.status == VisitStatus.scheduled));

  /// Completed and cancelled visits, latest first.
  List<Appointment> get past =>
      _sorted(_items.where((a) => a.status != VisitStatus.scheduled)).reversed
          .toList();

  Appointment? get next => upcoming.firstOrNull;

  List<Appointment> get today =>
      upcoming.where((a) => isSameDay(a.start, now())).toList();

  List<Appointment> forPatient(int patientId) =>
      [...upcoming, ...past].where((a) => a.patientId == patientId).toList();

  /// Free start times on [day]. [moving] does not block its own time.
  List<DateTime> freeSlots(DateTime day, {Appointment? moving}) {
    final step = Appointment.length.inMinutes;
    return [
      for (var m = openingHour * 60; m < closingHour * 60; m += step)
        DateTime(day.year, day.month, day.day, m ~/ 60, m % 60),
    ].where((slot) {
      if (!slot.isAfter(now()) || slot == moving?.start) return false;
      return !upcoming.any((a) => a.id != moving?.id && a.overlaps(slot));
    }).toList();
  }

  Appointment book({
    required int patientId,
    required DateTime start,
    required String reason,
    required VisitKind kind,
  }) {
    final item = Appointment(
      id: _nextId++,
      patientId: patientId,
      start: start,
      reason: reason,
      kind: kind,
    );
    _items.add(item);
    notifyListeners();
    return item;
  }

  void reschedule(Appointment item, DateTime start) =>
      replace(item.copyWith(start: start, joined: false));
  void join(Appointment item) => replace(item.copyWith(joined: true));
  void complete(Appointment item) =>
      replace(item.copyWith(status: VisitStatus.completed));
  void cancel(Appointment item) =>
      replace(item.copyWith(status: VisitStatus.cancelled));

  /// Updates the visit with the same id, also to undo a change.
  void replace(Appointment item) {
    final index = _items.indexWhere((a) => a.id == item.id);
    if (index < 0) return;
    _items[index] = item;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  static List<Appointment> _sorted(Iterable<Appointment> items) =>
      items.toList()..sort((a, b) => a.start.compareTo(b.start));
}
