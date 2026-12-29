import 'package:flutter_test/flutter_test.dart';
import 'package:peptide/models/compound.dart';
import 'package:peptide/models/dose.dart';
import 'package:peptide/models/dose_plan.dart';
import 'package:peptide/models/dose_schedule.dart';
import 'package:peptide/models/protocol.dart';
import 'package:peptide/models/reminder_settings.dart';
import 'package:peptide/models/vial.dart';
import 'package:peptide/state/check_in_store.dart';
import 'package:peptide/state/protocol_store.dart';
import 'package:peptide/utils/dates.dart';
import 'package:peptide/utils/numbers.dart';

// Wednesday
final today = DateTime(2025, 4, 16, 17);

ProtocolDraft draft({
  Frequency frequency = Frequency.weekly,
  DateTime? start,
  List<ClockTime> times = const [ClockTime(9, 0)],
  DosePlan plan = const DosePlan(steps: [DoseStep(amount: 5)]),
}) => ProtocolDraft(
  compound: Compound.catalog.first,
  form: SupplyForm.powder,
  plan: plan,
  schedule: DoseSchedule(
    frequency: frequency,
    start: start ?? DateTime(2025, 4, 17),
  ),
  reminders: ReminderSettings(times: times),
  vial: VialInput(
    drugMg: 25,
    volumeMl: 2,
    reconstitutedOn: DateTime(2025, 4, 16),
  ),
);

void main() {
  group('Vial', () {
    test('matches the values in the design', () {
      final result = const Vial(
        drugMg: 25,
        volumeMl: 2,
      ).draw(const Dose(5, DoseUnit.mg));
      expect(result.concentration, 12.5);
      expect(result.volumeMl, closeTo(0.4, 1e-9));
      expect(result.units, closeTo(40, 1e-9));
      expect(result.dosesPerVial, 5);

      final other = const Vial(
        drugMg: 25,
        volumeMl: 3,
      ).draw(const Dose(5, DoseUnit.mg));
      expect(other.concentration, closeTo(8.33, 0.01));
      expect(other.units, closeTo(60, 1e-9));
    });

    test('mg, mcg, mL and units describe the same draw', () {
      const vial = Vial(drugMg: 5, volumeMl: 2);
      for (final dose in const [
        Dose(0.25, DoseUnit.mg),
        Dose(250, DoseUnit.mcg),
        Dose(0.1, DoseUnit.ml),
        Dose(10, DoseUnit.units),
      ]) {
        expect(vial.draw(dose).units, closeTo(10, 1e-9), reason: dose.label);
      }
    });

    test('a syringe only holds its capacity', () {
      expect(SyringeSize.small.holds(30), isTrue);
      expect(SyringeSize.small.holds(40), isFalse);
    });
  });

  group('DosePlan', () {
    const plan = DosePlan(
      steps: [DoseStep(amount: 2.5), DoseStep(amount: 5, weeks: 2)],
    );

    test('changes dose at the right week and then stays there', () {
      expect(plan.doseInWeek(3).amount, 2.5);
      expect(plan.doseInWeek(4).amount, 5);
      expect(plan.doseInWeek(50).amount, 5);
      expect(plan.weeksOf(1), (5, 6));
    });

    test('asks for missing step values', () {
      expect(const DosePlan().issue, isNotNull);
      expect(plan.issue, isNull);
      expect(plan.addStep().issue, contains('step 3'));
      expect(plan.withWeeks(0, null).issue, contains('step 1'));
    });
  });

  group('DoseSchedule', () {
    final start = DateTime(2025, 4, 17);
    List<int> days(DoseSchedule s, [int count = 15]) => [
      for (var i = 0; i < count; i++)
        if (s.isDoseDay(addDays(start, i))) i,
    ];

    test('repeats at each frequency', () {
      expect(days(DoseSchedule(frequency: Frequency.weekly, start: start)), [
        0,
        7,
        14,
      ]);
      expect(
        days(DoseSchedule(frequency: Frequency.everyFiveDays, start: start)),
        [0, 5, 10],
      );
      // Mondays and Fridays, starting on a Thursday.
      final custom = DoseSchedule(
        frequency: Frequency.custom,
        weekdays: const {1, 5},
        start: start,
      );
      expect(days(custom), [1, 4, 8, 11]);
    });

    test('follows a cycle and stops on the last day', () {
      final cycle = DoseSchedule(
        frequency: Frequency.daily,
        start: start,
        mode: DurationMode.cycle,
        cycle: DosingCycle.fiveTwo,
      );
      expect(days(cycle, 9), [0, 1, 2, 3, 4, 7, 8]);
      final oneWeek = DoseSchedule(
        frequency: Frequency.daily,
        start: start,
        mode: DurationMode.weeks,
        weeks: 1,
      );
      expect(days(oneWeek).length, 7);
    });

    test('drops the cycle when it is no longer daily', () {
      final schedule = const DoseSchedule(
        frequency: Frequency.daily,
        mode: DurationMode.cycle,
      ).withFrequency(Frequency.weekly);
      expect(schedule.mode, DurationMode.endDate);
    });

    test('keeps weekly doses on the same day across clock changes', () {
      final schedule = DoseSchedule(
        frequency: Frequency.weekly,
        start: DateTime(2025, 3, 6),
      );
      expect(schedule.isDoseDay(DateTime(2025, 3, 13)), isTrue);
      expect(schedule.isDoseDay(DateTime(2025, 11, 6)), isTrue);
    });
  });

  group('ProtocolDraft', () {
    test('keeps one time a day unless the protocol is daily', () {
      final daily = draft(
        frequency: Frequency.daily,
        times: const [ClockTime(9, 0), ClockTime(20, 0)],
      );
      final weekly = daily.copyWith(
        schedule: daily.schedule.withFrequency(Frequency.weekly),
      );
      expect(daily.copyWith().reminders.times, hasLength(2));
      expect(weekly.reminders.times, hasLength(1));
    });

    test('rejects a dose that the vial cannot hold', () {
      expect(draft().vialIssue, isNull);
      final tooLarge = draft(
        plan: const DosePlan(steps: [DoseStep(amount: 50)]),
      );
      expect(tooLarge.vialIssue, contains('larger'));
    });

    test('pens need no vial', () {
      final pen = draft().copyWith(form: SupplyForm.pen);
      expect(pen.vialIssue, isNull);
      expect(pen.build('1').vial, isNull);
    });
  });

  group('ProtocolStore', () {
    late DateTime clock;
    late ProtocolStore store;
    setUp(() {
      clock = today;
      store = ProtocolStore(now: () => clock);
    });

    test('finds the next dose, even far in the future', () {
      store.add(draft());
      expect(store.today, isEmpty);
      expect(store.nextDose()!.time, DateTime(2025, 4, 17, 9));
      final later = store.add(draft(start: DateTime(2026, 4, 17)));
      expect(store.nextDose(protocol: later)!.time, DateTime(2026, 4, 17, 9));
    });

    test('logging moves to the next dose and uses the vial', () {
      final protocol = store.add(draft());
      expect(store.vialStatus(protocol)!.lastsUntil, DateTime(2025, 5, 15, 9));
      for (var i = 0; i < 2; i++) {
        store.log(store.nextDose()!, DoseAction.taken);
      }
      expect(store.nextDose()!.time, DateTime(2025, 5, 1, 9));
      final status = store.vialStatus(protocol)!;
      expect((status.dosesLeft, status.dosesPerVial), (3, 5));
      expect(status.fractionLeft, closeTo(0.6, 1e-9));
      expect(status.lastsUntil, DateTime(2025, 5, 15, 9));
    });

    test('skipping uses nothing, and undo restores the dose', () {
      final protocol = store.add(draft());
      final event = store.nextDose()!;
      store.log(event, DoseAction.skipped);
      expect(store.vialStatus(protocol)!.dosesLeft, 5);
      store.undoLog(event);
      expect(store.nextDose()!.time, event.time);
    });

    test('rescheduling moves one dose only', () {
      store.add(draft());
      store.reschedule(store.nextDose()!, DateTime(2025, 4, 19, 12));
      final next = store.upcoming();
      expect(next[0].time, DateTime(2025, 4, 19, 12));
      expect(next[1].time, DateTime(2025, 4, 24, 9));
    });

    test('a new vial starts full', () {
      final protocol = store.add(draft());
      store.log(store.nextDose()!, DoseAction.taken);
      store.startNewVial(protocol, mg: 10, ml: 1);
      final updated = store.byId(protocol.id)!;
      expect(updated.vial!.number, 2);
      expect(store.vialStatus(updated)!.fractionLeft, 1);
      expect(store.vialStatus(updated)!.dosesPerVial, 2);
    });

    test('doses left follow a dose increase', () {
      final protocol = store.add(
        draft(
          plan: const DosePlan(
            steps: [DoseStep(amount: 5), DoseStep(amount: 7.5)],
          ),
        ),
      );
      // Four 0.4 mL doses leave 0.4 mL, too little for the next 0.6 mL.
      final status = store.vialStatus(protocol)!;
      expect(status.dosesLeft, 4);
      expect(status.lastsUntil, DateTime(2025, 5, 8, 9));
    });

    test('counts streak weeks', () {
      store.add(draft(start: DateTime(2025, 4, 16)));
      expect(store.streakWeeks, 0);
      store.log(store.nextDose()!, DoseAction.taken);
      clock = DateTime(2025, 4, 23, 17);
      store.log(store.nextDose()!, DoseAction.taken);
      expect(store.streakWeeks, 2);
      // The next week has just begun, and its dose is not taken yet.
      clock = DateTime(2025, 4, 30, 8);
      expect(store.streakWeeks, 2);
      clock = DateTime(2025, 5, 10);
      expect(store.streakWeeks, 0);
    });
  });

  test('daily check-in resets, but the last weight is kept', () {
    var clock = today;
    final store = CheckInStore(now: () => clock)
      ..logWeight(76)
      ..setGlasses(8)
      ..logSymptom(Symptom.great);
    expect(store.completed, 3);
    clock = addDays(today, 1);
    expect(store.completed, 0);
    expect(store.weightKg, 76);
  });

  test('formats and parses numbers', () {
    expect(formatNumber(100), '100');
    expect(formatNumber(12.5), '12.5');
    expect(formatNumber(10, decimals: 0), '10');
    expect(parseNumber('2,5'), 2.5);
    expect(parseNumber('abc'), isNull);
    expect(formatTime(0, 5), '12:05 AM');
    expect(formatTime(20, 0), '8:00 PM');
  });
}
