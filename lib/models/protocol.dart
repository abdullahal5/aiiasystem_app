import '../utils/dates.dart';
import '../utils/numbers.dart';
import 'compound.dart';
import 'dose.dart';
import 'dose_plan.dart';
import 'dose_schedule.dart';
import 'reminder_settings.dart';
import 'vial.dart';

/// A complete, valid protocol.
class Protocol {
  const Protocol({
    required this.id,
    required this.compound,
    required this.form,
    required this.plan,
    required this.schedule,
    required this.reminders,
    this.vial,
  });

  final String id;
  final Compound compound;
  final SupplyForm form;
  final DosePlan plan;
  final DoseSchedule schedule;
  final ReminderSettings reminders;

  /// Null for pens.
  final Vial? vial;

  Dose doseOn(DateTime day) =>
      plan.doseInWeek(daysBetween(schedule.start!, day) ~/ 7);

  /// Label and value for each part, used by the review and details screens.
  List<(String, String)> get summary {
    final vial = this.vial;
    return [
      ('Compound & form', '${compound.name} · ${form.title}'),
      ('Dose', plan.summary),
      ('Schedule', schedule.summary),
      ('Reminders', reminders.summary),
      if (vial != null)
        (
          'Vial & draw',
          '${formatNumber(vial.drugMg)} mg '
              '${form == SupplyForm.powder ? '+' : 'in'} '
              '${formatNumber(vial.volumeMl)} mL · '
              '${formatNumber(vial.draw(plan.allDoses.first).units, decimals: 1)} units',
        ),
    ];
  }

  Protocol withVial(Vial vial) => Protocol(
    id: id,
    compound: compound,
    form: form,
    plan: plan,
    schedule: schedule,
    reminders: reminders,
    vial: vial,
  );
}

/// Vial values while they are being typed.
class VialInput {
  const VialInput({this.drugMg, this.volumeMl, this.reconstitutedOn});

  final double? drugMg;
  final double? volumeMl;
  final DateTime? reconstitutedOn;

  Vial? toVial() => (drugMg ?? 0) > 0 && (volumeMl ?? 0) > 0
      ? Vial(
          drugMg: drugMg!,
          volumeMl: volumeMl!,
          reconstitutedOn: reconstitutedOn,
        )
      : null;

  VialInput withDrug(double? value) => VialInput(
    drugMg: value,
    volumeMl: volumeMl,
    reconstitutedOn: reconstitutedOn,
  );

  VialInput withVolume(double? value) => VialInput(
    drugMg: drugMg,
    volumeMl: value,
    reconstitutedOn: reconstitutedOn,
  );

  VialInput withDate(DateTime value) =>
      VialInput(drugMg: drugMg, volumeMl: volumeMl, reconstitutedOn: value);
}

/// Answers from the setup flow. Each step has its own `issue`.
class ProtocolDraft {
  const ProtocolDraft({
    this.compound,
    this.form,
    this.plan = const DosePlan(),
    this.schedule = const DoseSchedule(),
    this.reminders = const ReminderSettings(),
    this.vial = const VialInput(),
  });

  final Compound? compound;
  final SupplyForm? form;
  final DosePlan plan;
  final DoseSchedule schedule;
  final ReminderSettings reminders;
  final VialInput vial;

  /// Several doses a day are only offered for daily protocols, so a weekly
  /// dose cannot be doubled by accident.
  bool get allowsSeveralTimes => schedule.frequency == Frequency.daily;

  bool get needsVial => form?.isVial ?? true;

  String? get compoundIssue {
    if (compound == null) return 'Select a compound';
    if (form == null) return 'Choose how it is supplied';
    return null;
  }

  String? get vialIssue {
    if (!needsVial) return null;
    final isPowder = form == SupplyForm.powder;
    if ((vial.drugMg ?? 0) <= 0) return 'Enter the amount in the vial';
    if ((vial.volumeMl ?? 0) <= 0) {
      return isPowder ? 'Enter the water added' : 'Enter the liquid volume';
    }
    if (isPowder && vial.reconstitutedOn == null) {
      return 'Choose the reconstitution date';
    }
    final filled = vial.toVial()!;
    if (plan.allDoses.any((d) => filled.draw(d).dosesPerVial < 1)) {
      return 'A dose is larger than this vial. Check your values';
    }
    return null;
  }

  Protocol build(String id) => Protocol(
    id: id,
    compound: compound!,
    form: form!,
    plan: plan,
    schedule: schedule,
    reminders: reminders,
    vial: needsVial ? vial.toVial() : null,
  );

  ProtocolDraft copyWith({
    Compound? compound,
    SupplyForm? form,
    DosePlan? plan,
    DoseSchedule? schedule,
    ReminderSettings? reminders,
    VialInput? vial,
  }) {
    final next = ProtocolDraft(
      compound: compound ?? this.compound,
      form: form ?? this.form,
      plan: plan ?? this.plan,
      schedule: schedule ?? this.schedule,
      reminders: reminders ?? this.reminders,
      vial: vial ?? this.vial,
    );
    final times = next.reminders.times;
    return next.allowsSeveralTimes || times.length < 2
        ? next
        : next.copyWith(
            reminders: next.reminders.copyWith(times: [times.first]),
          );
  }
}
