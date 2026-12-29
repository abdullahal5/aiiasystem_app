import 'package:flutter/material.dart';

import '../models/calculator_input.dart';
import '../models/compound.dart';
import '../models/dose_plan.dart';
import '../models/protocol.dart';
import '../state/app_scope.dart';
import '../utils/dates.dart';
import '../widgets/app_message.dart';
import 'calculator/calculator_screen.dart';
import 'protocol/protocol_details_screen.dart';
import 'protocol/protocol_setup_flow.dart';

Future<T?> _push<T>(NavigatorState navigator, Widget screen) =>
    navigator.push<T>(MaterialPageRoute<T>(builder: (_) => screen));

void openProtocolSetup(
  NavigatorState navigator, {
  ProtocolDraft draft = const ProtocolDraft(),
}) => _push<void>(navigator, ProtocolSetupFlow(initial: draft));

void openProtocolDetails(BuildContext context, Protocol protocol) =>
    _push<void>(
      Navigator.of(context),
      ProtocolDetailsScreen(protocolId: protocol.id),
    );

/// Calculator without a protocol. A confirmed result can start a new one.
Future<void> openCalculator(NavigatorState navigator, DateTime today) async {
  final input = await _push<CalculatorInput>(
    navigator,
    const CalculatorScreen(actionLabel: 'Use in a new protocol'),
  );
  if (input == null || !navigator.mounted) return;
  openProtocolSetup(
    navigator,
    draft: ProtocolDraft(
      form: SupplyForm.powder,
      plan: DosePlan(
        unit: input.doseUnit,
        steps: [DoseStep(amount: input.dose)],
      ),
      vial: VialInput(
        drugMg: input.powderMg,
        volumeMl: input.waterMl,
        reconstitutedOn: dateOnly(today),
      ),
    ),
  );
}

/// Calculator for a protocol's vial. A confirmed result starts a new vial.
Future<void> openReconstitutionHelper(
  BuildContext context,
  Protocol protocol,
) async {
  final store = AppScope.of(context).protocols;
  final vial = protocol.vial!;
  final status = store.vialStatus(protocol)!;
  final dose =
      store.nextDose(protocol: protocol)?.dose ?? protocol.plan.allDoses.last;
  final input = await _push<CalculatorInput>(
    Navigator.of(context),
    CalculatorScreen(
      initial: CalculatorInput.fromVial(
        drugMg: vial.drugMg,
        volumeMl: vial.volumeMl,
        dose: dose,
      ),
      link: CalculatorLink(
        name: protocol.compound.name,
        usedMl: vial.volumeMl * (1 - status.fractionLeft),
      ),
      actionLabel: 'Start vial ${vial.number + 1} with these values',
    ),
  );
  if (input == null) return;
  store.startNewVial(protocol, mg: input.powderMg!, ml: input.waterMl!);
  if (context.mounted) {
    showAppMessage(context, 'Vial ${vial.number + 1} started.');
  }
}
