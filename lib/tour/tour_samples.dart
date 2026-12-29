import 'dart:math' as math;

import '../models/birth_date.dart';
import '../models/calculator_input.dart';
import '../models/compound.dart';
import '../models/dose.dart';
import '../models/dose_plan.dart';
import '../models/dose_schedule.dart';
import '../models/emergency_contact.dart';
import '../models/medical_history.dart';
import '../models/protocol.dart';
import '../models/reminder_settings.dart';
import '../models/tracking_goal.dart';
import '../models/user_profile.dart';
import '../models/vial.dart';
import '../services/auth_service.dart';
import '../state/app_scope.dart';
import '../state/check_in_store.dart';
import '../state/protocol_store.dart';
import '../utils/dates.dart';

/// Sample answers for tour mode. Each method keeps valid answers and only
/// replaces what is missing. Nothing here is a dosing recommendation.
abstract final class TourSamples {
  static const hint = 'Tour mode: continue with sample answers';

  static const profile = UserProfile(
    name: 'Sarah Miller',
    email: 'sarah@example.com',
  );
  static const password = DemoAuthService.demoPassword;
  static const birthDate = BirthDate(year: 1990, month: 9, day: 14);
  static const goal = TrackingGoal.both;
  static const contact = EmergencyContact(
    name: 'Elena Rivera',
    relationship: 'Spouse',
    phone: '+1 (555) 234-8901',
  );
  static const medication = Medication(
    name: 'Metformin',
    dose: '500mg',
    schedule: 'Oral (daily with dinner)',
  );

  static MedicalHistory history(MedicalHistory current) {
    var next = current;
    if (next.allergies.isEmpty) next = next.withNoAllergies(true);
    if (next.conditions.isEmpty) next = next.withNoConditions(true);
    return next;
  }

  static DosePlan plan(DosePlan current) {
    final amount = switch (current.unit) {
      DoseUnit.mg => 5.0,
      DoseUnit.mcg => 250.0,
      DoseUnit.ml => 0.4,
      DoseUnit.units => 40.0,
    };
    return DosePlan(
      unit: current.unit,
      steps: [
        for (final step in current.steps)
          DoseStep(
            amount: (step.amount ?? 0) > 0 ? step.amount : amount,
            weeks: (step.weeks ?? 0) > 0 ? step.weeks : 4,
          ),
      ],
    );
  }

  static DoseSchedule schedule(DoseSchedule current, DateTime today) {
    final start = current.start ?? dateOnly(today);
    final end = current.endDate;
    return DoseSchedule(
      frequency: current.frequency ?? Frequency.weekly,
      weekdays: current.weekdays.isEmpty ? {start.weekday} : current.weekdays,
      start: start,
      mode: current.mode,
      endDate: end != null && end.isBefore(start) ? null : end,
      weeks: (current.weeks ?? 0) > 0 ? current.weeks : 12,
      cycle: current.cycle ?? DosingCycle.fiveTwo,
    );
  }

  /// A vial that always holds at least five of the largest dose.
  static Vial vialFor(Iterable<Dose> doses) {
    var drugMg = 25.0;
    var volumeMl = 2.0;
    for (final dose in doses) {
      switch (dose.unit) {
        case DoseUnit.mg:
          drugMg = math.max(drugMg, dose.amount * 5);
        case DoseUnit.mcg:
          drugMg = math.max(drugMg, dose.amount / 1000 * 5);
        case DoseUnit.ml:
          volumeMl = math.max(volumeMl, dose.amount * 5);
        case DoseUnit.units:
          volumeMl = math.max(volumeMl, dose.amount / unitsPerMl * 5);
      }
    }
    return Vial(drugMg: drugMg, volumeMl: volumeMl);
  }

  /// Completes one step of the protocol setup, counting from 0.
  static ProtocolDraft protocolStep(
    ProtocolDraft draft,
    int step,
    DateTime today,
  ) {
    switch (step) {
      case 0:
        return draft.copyWith(
          compound: draft.compound ?? Compound.catalog.first,
          form: draft.form ?? SupplyForm.powder,
        );
      case 1:
        return draft.copyWith(plan: plan(draft.plan));
      case 2:
        return draft.copyWith(schedule: schedule(draft.schedule, today));
      case 3:
        return draft.copyWith(
          reminders: draft.reminders.copyWith(times: const [ClockTime(9, 0)]),
        );
      default:
        final sample = vialFor(draft.plan.allDoses);
        final date = draft.vial.reconstitutedOn ?? dateOnly(today);
        // Keeps the vial if only its date was missing.
        final dated = draft.copyWith(vial: draft.vial.withDate(date));
        return dated.vialIssue == null
            ? dated
            : draft.copyWith(
                vial: VialInput(
                  drugMg: sample.drugMg,
                  volumeMl: sample.volumeMl,
                  reconstitutedOn: date,
                ),
              );
    }
  }

  /// Values that always give a usable draw.
  static CalculatorInput calculator(CalculatorInput current) {
    final largest = current.withSyringe(SyringeSize.large);
    if (largest.issue == null) return largest;
    final dose = current.desiredDose ?? const Dose(5, DoseUnit.mg);
    final vial = vialFor([dose]);
    return CalculatorInput.fromVial(
      drugMg: vial.drugMg,
      volumeMl: vial.volumeMl,
      dose: dose,
    );
  }

  /// Fills Home with two protocols and some history.
  static void seed(AppServices services) {
    services.session.signIn(profile);
    final store = services.protocols;
    if (store.protocols.isNotEmpty) return;
    final today = dateOnly(services.now());

    final weekly = store.add(
      ProtocolDraft(
        compound: Compound.catalog.first,
        form: SupplyForm.powder,
        plan: const DosePlan(steps: [DoseStep(amount: 5)]),
        schedule: DoseSchedule(
          frequency: Frequency.weekly,
          start: addDays(today, -13),
        ),
        reminders: const ReminderSettings(times: [ClockTime(9, 0)]),
        vial: VialInput(
          drugMg: 25,
          volumeMl: 2,
          reconstitutedOn: addDays(today, -13),
        ),
      ),
    );
    for (final event in store.eventsBetween(
      addDays(today, -13),
      today,
      protocol: weekly,
    )) {
      store.log(event, DoseAction.taken);
    }
    store.add(
      ProtocolDraft(
        compound: Compound.catalog.firstWhere((c) => c.name == 'BPC-157'),
        form: SupplyForm.powder,
        plan: const DosePlan(
          unit: DoseUnit.mcg,
          steps: [DoseStep(amount: 250)],
        ),
        schedule: DoseSchedule(frequency: Frequency.daily, start: today),
        reminders: const ReminderSettings(times: [ClockTime(20, 0)]),
        vial: VialInput(drugMg: 5, volumeMl: 2, reconstitutedOn: today),
      ),
    );
    services.checkIns
      ..logWeight(76.4)
      ..setGlasses(6)
      ..logSymptom(Symptom.great);
  }
}
