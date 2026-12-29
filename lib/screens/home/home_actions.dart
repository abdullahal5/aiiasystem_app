import 'package:flutter/material.dart';

import '../../models/body_metrics.dart';
import '../../state/app_scope.dart';
import '../../state/check_in_store.dart';
import '../../state/protocol_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/dates.dart';
import '../../utils/numbers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_message.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/icon_tile.dart';
import '../../widgets/initials_tile.dart';
import '../../widgets/number_sheet.dart';
import '../../widgets/option_sheet.dart';
import '../navigation.dart';

Future<void> logWeight(BuildContext context) async {
  final services = AppScope.of(context);
  final units = services.session.units;
  final current = services.checkIns.weightKg;
  final weight = await showNumberSheet(
    context,
    title: 'Log weight',
    unit: units.weightUnit,
    initial: current == null
        ? ''
        : formatNumber(units.weightFromKg(current), decimals: 1),
    min: units.weightFromKg(BodyMetrics.minKg),
    max: units.weightFromKg(BodyMetrics.maxKg),
  );
  if (weight != null) services.checkIns.logWeight(units.weightToKg(weight));
}

Future<void> logSymptom(BuildContext context) async {
  final store = AppScope.of(context).checkIns;
  final symptom = await showOptionSheet<Symptom>(
    context,
    title: 'How are you feeling?',
    options: Symptom.values,
    labelOf: (symptom) => symptom.label,
    selected: store.symptom,
  );
  if (symptom != null) store.logSymptom(symptom);
}

/// Doses can be logged up to this long before their time without a question.
const _earlyMargin = Duration(hours: 1);

Future<void> takeDose(BuildContext context, DoseEvent event) async {
  final services = AppScope.of(context);
  final now = services.now();
  if (event.time.difference(now) > _earlyMargin) {
    final day = formatRelativeDay(event.time, now);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Log this dose early?',
      message:
          '${event.protocol.compound.name} ${event.dose.label} is scheduled '
          'for $day at ${formatTime(event.time.hour, event.time.minute)}. '
          'Only log it if you have already taken it.',
      confirmLabel: 'I took it',
    );
    if (!confirmed) return;
  }
  services.protocols.log(event, DoseAction.taken);
  if (!context.mounted) return;
  showAppMessage(
    context,
    '${event.protocol.compound.name} logged.',
    onUndo: () => services.protocols.undoLog(event),
  );
}

void skipDose(BuildContext context, DoseEvent event) {
  final store = AppScope.of(context).protocols..log(event, DoseAction.skipped);
  showAppMessage(
    context,
    '${event.protocol.compound.name} skipped.',
    onUndo: () => store.undoLog(event),
  );
}

/// Moves one dose. It cannot pass the dose that follows it, so two doses never
/// end up in the wrong order.
Future<void> rescheduleDose(BuildContext context, DoseEvent event) async {
  final services = AppScope.of(context);
  final store = services.protocols;
  final today = dateOnly(services.now());
  const maxMove = ProtocolStore.maxMoveDays;

  DateTime latest(DateTime a, DateTime b) => a.isAfter(b) ? a : b;
  final following = store
      .upcoming(protocol: event.protocol)
      .where((other) => other.time.isAfter(event.time))
      .firstOrNull;
  final firstDay = latest(today, dateOnly(addDays(event.original, -maxMove)));
  var lastDay = dateOnly(addDays(event.original, maxMove));
  if (following != null && dateOnly(following.time).isBefore(lastDay)) {
    lastDay = dateOnly(following.time);
  }
  lastDay = latest(lastDay, firstDay);

  final day = await showDatePicker(
    context: context,
    initialDate: latest(dateOnly(event.time), firstDay),
    firstDate: firstDay,
    lastDate: lastDay,
    helpText: 'Move ${event.protocol.compound.name} dose',
  );
  if (day == null || !context.mounted) return;
  final clock = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(event.time),
  );
  if (clock == null || !context.mounted) return;

  final time = DateTime(day.year, day.month, day.day, clock.hour, clock.minute);
  if (time.isBefore(services.now())) {
    showAppMessage(
      context,
      'Choose a time in the future.',
      tone: MessageTone.warning,
    );
  } else if (following != null && !time.isBefore(following.time)) {
    showAppMessage(
      context,
      'Choose a time before your following dose.',
      tone: MessageTone.warning,
    );
  } else {
    store.reschedule(event, time);
    showAppMessage(context, 'Moved to ${formatMoment(time, services.now())}.');
  }
}

Future<void> showUpcomingDoses(BuildContext context) {
  final services = AppScope.of(context);
  final events = services.protocols.upcoming().take(20).toList();
  return showAppSheet<void>(
    context,
    eyebrow: 'Calendar',
    title: 'Upcoming doses',
    builder: (context) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      children: [
        if (events.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No doses scheduled. Create a protocol to see them here.',
              style: AppText.body,
            ),
          ),
        for (final event in events)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                spacing: 12,
                children: [
                  InitialsTile(event.protocol.compound.initials),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${formatRelativeDay(event.time, services.now())} · '
                          '${formatTime(event.time.hour, event.time.minute)}',
                          style: AppText.itemTitle,
                        ),
                        Text(
                          '${event.protocol.compound.name} · '
                          '${event.dose.label}',
                          style: AppText.small,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

/// Everything that can be added from any tab.
Future<void> showQuickAdd(BuildContext context) async {
  final services = AppScope.of(context);
  final next = services.protocols.nextDose();
  final checkIns = services.checkIns;
  final actions = <(IconData, String, VoidCallback)>[
    if (next != null)
      (
        Icons.check_circle_outline_rounded,
        'Log ${next.protocol.compound.name} dose',
        () => takeDose(context, next),
      ),
    (Icons.monitor_weight_outlined, 'Log weight', () => logWeight(context)),
    (
      Icons.water_drop_outlined,
      'Add a glass of water',
      () => checkIns.setGlasses(checkIns.glasses + 1),
    ),
    (Icons.monitor_heart_outlined, 'Log symptom', () => logSymptom(context)),
    (
      Icons.medication_outlined,
      'New protocol',
      () => openProtocolSetup(Navigator.of(context)),
    ),
  ];
  final run = await showAppSheet<VoidCallback>(
    context,
    title: 'Quick Add',
    builder: (sheet) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        for (final (icon, label, action) in actions)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            leading: IconTile(icon: icon, size: 40),
            title: Text(label, style: AppText.itemTitle),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
            ),
            onTap: () => Navigator.of(sheet).pop(action),
          ),
      ],
    ),
  );
  if (context.mounted) run?.call();
}
