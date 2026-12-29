import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/dose.dart';
import '../models/protocol.dart';
import '../models/vial.dart';
import '../utils/dates.dart';

enum DoseAction { taken, skipped }

class DoseLog {
  const DoseLog({
    required this.action,
    required this.at,
    this.vialNumber,
    this.drawMl = 0,
  });

  final DoseAction action;
  final DateTime at;
  final int? vialNumber;
  final double drawMl;
}

/// One scheduled dose.
class DoseEvent {
  const DoseEvent({
    required this.protocol,
    required this.original,
    required this.time,
    required this.dose,
    this.log,
  });

  final Protocol protocol;

  /// Time from the schedule. Identifies the dose even after it is moved.
  final DateTime original;

  /// When it is planned now.
  final DateTime time;
  final Dose dose;
  final DoseLog? log;
}

class VialStatus {
  const VialStatus({
    required this.dosesLeft,
    required this.dosesPerVial,
    required this.fractionLeft,
    required this.lastsUntil,
  });

  final int dosesLeft;

  /// Doses taken from this vial plus the ones left.
  final int dosesPerVial;
  final double fractionLeft;

  /// Day of the last dose this vial covers.
  final DateTime? lastsUntil;
}

typedef _DoseKey = (String, DateTime);

/// Active protocols and their dose history. In memory only.
class ProtocolStore extends ChangeNotifier {
  ProtocolStore({required this.now});

  final DateTime Function() now;

  final _protocols = <Protocol>[];
  final _logs = <_DoseKey, DoseLog>{};
  final _moved = <_DoseKey, DateTime>{};
  int _nextId = 1;

  /// How far a dose can be moved from its original day.
  static const maxMoveDays = 30;
  static const _lookAheadDays = 120;

  List<Protocol> get protocols => List.unmodifiable(_protocols);

  Protocol? byId(String id) =>
      _protocols.where((protocol) => protocol.id == id).firstOrNull;

  Protocol add(ProtocolDraft draft) {
    final protocol = draft.build('${_nextId++}');
    _protocols.add(protocol);
    notifyListeners();
    return protocol;
  }

  void remove(Protocol protocol) {
    _protocols.removeWhere((p) => p.id == protocol.id);
    _logs.removeWhere((key, _) => key.$1 == protocol.id);
    _moved.removeWhere((key, _) => key.$1 == protocol.id);
    notifyListeners();
  }

  void startNewVial(
    Protocol protocol, {
    required double mg,
    required double ml,
  }) {
    final index = _protocols.indexWhere((p) => p.id == protocol.id);
    if (index < 0) return;
    _protocols[index] = protocol.withVial(
      Vial(
        drugMg: mg,
        volumeMl: ml,
        reconstitutedOn: dateOnly(now()),
        number: (protocol.vial?.number ?? 0) + 1,
      ),
    );
    notifyListeners();
  }

  void log(DoseEvent event, DoseAction action) {
    final vial = byId(event.protocol.id)?.vial;
    _logs[_keyOf(event)] = DoseLog(
      action: action,
      at: now(),
      vialNumber: vial?.number,
      drawMl: action == DoseAction.taken && vial != null
          ? vial.draw(event.dose).volumeMl
          : 0,
    );
    notifyListeners();
  }

  void undoLog(DoseEvent event) {
    _logs.remove(_keyOf(event));
    notifyListeners();
  }

  void reschedule(DoseEvent event, DateTime time) {
    _moved[_keyOf(event)] = time;
    notifyListeners();
  }

  _DoseKey _keyOf(DoseEvent event) => (event.protocol.id, event.original);

  /// Doses planned from [from] up to, but not including, [to].
  List<DoseEvent> eventsBetween(
    DateTime from,
    DateTime to, {
    Protocol? protocol,
  }) {
    final events = <DoseEvent>[];
    for (final p in protocol == null ? _protocols : [protocol]) {
      // Moved doses can come from outside the requested range.
      final earliest = addDays(dateOnly(from), -maxMoveDays);
      final start = p.schedule.start!;
      var day = earliest.isBefore(start) ? start : earliest;
      final last = addDays(to, maxMoveDays);
      for (; day.isBefore(last); day = addDays(day, 1)) {
        if (!p.schedule.isDoseDay(day)) continue;
        for (final clock in p.reminders.times) {
          final original = clock.on(day);
          final time = _moved[(p.id, original)] ?? original;
          if (time.isBefore(from) || !time.isBefore(to)) continue;
          events.add(
            DoseEvent(
              protocol: p,
              original: original,
              time: time,
              dose: p.doseOn(day),
              log: _logs[(p.id, original)],
            ),
          );
        }
      }
    }
    return events..sort((a, b) => a.time.compareTo(b.time));
  }

  List<DoseEvent> get today {
    final start = dateOnly(now());
    return eventsBetween(start, addDays(start, 1));
  }

  /// Doses still to take, including any that are due today.
  List<DoseEvent> upcoming({Protocol? protocol}) {
    final today = dateOnly(now());
    // A protocol can start long after today.
    final starts = (protocol == null ? _protocols : [protocol]).map(
      (p) => daysBetween(today, p.schedule.start!),
    );
    final offset = starts.fold(0, math.max);
    return eventsBetween(
      today,
      addDays(today, offset + _lookAheadDays),
      protocol: protocol,
    ).where((event) => event.log == null).toList();
  }

  DoseEvent? nextDose({Protocol? protocol}) =>
      upcoming(protocol: protocol).firstOrNull;

  /// Null for protocols without a vial.
  VialStatus? vialStatus(Protocol protocol) {
    final vial = protocol.vial;
    if (vial == null) return null;
    final taken = _logs.entries
        .where((e) => e.key.$1 == protocol.id)
        .map((e) => e.value)
        .where(
          (log) =>
              log.action == DoseAction.taken && log.vialNumber == vial.number,
        );
    final used = taken.fold(0.0, (total, log) => total + log.drawMl);
    final leftMl = math.max(0.0, vial.volumeMl - used);

    // Walks through the real upcoming doses, because titration changes how
    // much each one uses.
    final next = upcoming(protocol: protocol);
    var remaining = leftMl;
    var covered = 0;
    for (final event in next) {
      remaining -= vial.draw(event.dose).volumeMl;
      if (remaining < -1e-6) break;
      covered++;
    }
    // When the schedule ends first, the vial still holds more doses.
    final outlastsSchedule = covered == next.length;
    final left = outlastsSchedule
        ? Vial.wholeDoses(
            leftMl,
            vial.draw(next.lastOrNull?.dose ?? protocol.doseOn(now())).volumeMl,
          )
        : covered;
    return VialStatus(
      dosesLeft: left,
      dosesPerVial: taken.length + left,
      fractionLeft: leftMl / vial.volumeMl,
      lastsUntil: covered == 0 ? null : next[covered - 1].time,
    );
  }

  /// Weeks in a row with at least one dose taken. The current week only counts
  /// once a dose is taken, but it does not break the streak before that.
  int get streakWeeks {
    final today = now();
    final weeks = _logs.values
        .where((log) => log.action == DoseAction.taken)
        .map((log) => daysBetween(log.at, today) ~/ 7)
        .toSet();
    final first = weeks.contains(0) ? 0 : 1;
    var week = first;
    while (weeks.contains(week)) {
      week++;
    }
    return week - first;
  }
}
