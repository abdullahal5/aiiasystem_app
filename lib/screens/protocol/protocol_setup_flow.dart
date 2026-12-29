import 'package:flutter/material.dart';

import '../../app_info.dart';
import '../../models/calculator_input.dart';
import '../../models/protocol.dart';
import '../../state/app_scope.dart';
import '../../tour/tour_samples.dart';
import '../../utils/dates.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/screen_heading.dart';
import '../../widgets/step_flow.dart';
import '../calculator/calculator_screen.dart';
import 'compound_step.dart';
import 'dose_step.dart';
import 'protocol_ready_screen.dart';
import 'reminders_step.dart';
import 'review_sheet.dart';
import 'schedule_step.dart';
import 'vial_step.dart';

/// Creates a protocol. Pens have no vial, so they skip the last step.
class ProtocolSetupFlow extends StatefulWidget {
  const ProtocolSetupFlow({super.key, this.initial = const ProtocolDraft()});

  final ProtocolDraft initial;

  @override
  State<ProtocolSetupFlow> createState() => _ProtocolSetupFlowState();
}

class _ProtocolSetupFlowState extends State<ProtocolSetupFlow> {
  late ProtocolDraft _draft = widget.initial;
  int _index = 0;

  DateTime get _today => dateOnly(AppScope.of(context).now());

  void _update(ProtocolDraft draft) => setState(() => _draft = draft);

  List<FlowStep> get _steps {
    const review = 'Review protocol';
    return [
      FlowStep(
        number: 1,
        heading: const ScreenHeading(
          title: 'Compound & form',
          description: 'Choose what you are tracking and how it is supplied.',
        ),
        issue: _draft.compoundIssue,
        body: CompoundStep(
          compound: _draft.compound,
          form: _draft.form,
          onCompound: (value) => _update(_draft.copyWith(compound: value)),
          onForm: (value) => _update(_draft.copyWith(form: value)),
        ),
      ),
      FlowStep(
        number: 2,
        heading: const ScreenHeading(
          title: 'Dose & titration',
          description:
              'Enter only the dose provided by your healthcare professional.',
        ),
        issue: _draft.plan.issue,
        body: DoseStepForm(
          plan: _draft.plan,
          onChanged: (value) => _update(_draft.copyWith(plan: value)),
        ),
      ),
      FlowStep(
        number: 3,
        heading: const ScreenHeading(
          title: 'Schedule',
          description: 'Set when this protocol begins and repeats.',
        ),
        issue: _draft.schedule.issue,
        body: ScheduleStep(
          today: _today,
          schedule: _draft.schedule,
          onChanged: (value) => _update(_draft.copyWith(schedule: value)),
        ),
      ),
      FlowStep(
        number: 4,
        heading: const ScreenHeading(
          title: 'Reminders',
          description:
              'Choose when ${AppInfo.name} should send private reminders.',
        ),
        issue: _draft.reminders.issue,
        buttonLabel: _draft.needsVial ? 'Continue' : review,
        body: RemindersStep(
          reminders: _draft.reminders,
          allowsSeveralTimes: _draft.allowsSeveralTimes,
          doseLabel: _draft.plan.issue == null
              ? _draft.plan.allDoses.first.label
              : 'your dose',
          onChanged: (value) => _update(_draft.copyWith(reminders: value)),
        ),
      ),
      if (_draft.needsVial)
        FlowStep(
          number: 5,
          heading: const ScreenHeading(
            title: 'Vial details',
            description: 'Add vial values to calculate concentration and draw.',
          ),
          // The body is only valid once the earlier steps are complete.
          issue: _index == 4 ? _draft.vialIssue : null,
          buttonLabel: review,
          body: _index < 4
              ? const SizedBox()
              : VialStep(
                  today: _today,
                  form: _draft.form!,
                  dose: _draft.plan.allDoses.first,
                  vial: _draft.vial,
                  onChanged: (value) => _update(_draft.copyWith(vial: value)),
                  onOpenCalculator: _openCalculator,
                ),
        ),
    ];
  }

  Future<void> _openCalculator() async {
    final input = await Navigator.of(context).push(
      MaterialPageRoute<CalculatorInput>(
        builder: (_) => CalculatorScreen(
          initial: CalculatorInput.fromVial(
            drugMg: _draft.vial.drugMg,
            volumeMl: _draft.vial.volumeMl,
            dose: _draft.plan.allDoses.first,
          ),
          link: CalculatorLink(name: _draft.compound!.name),
        ),
      ),
    );
    if (input == null) return;
    _update(
      _draft.copyWith(
        vial: _draft.vial.withDrug(input.powderMg).withVolume(input.waterMl),
      ),
    );
  }

  Future<void> _back() async {
    FocusScope.of(context).unfocus();
    if (_index > 0) {
      setState(() => _index--);
      return;
    }
    final navigator = Navigator.of(context);
    if (_draft.compound != null &&
        !await showConfirmDialog(
          context,
          title: 'Discard this protocol?',
          message: 'Your answers will not be saved.',
          confirmLabel: 'Discard',
          cancelLabel: 'Keep editing',
          destructive: true,
        )) {
      return;
    }
    navigator.pop();
  }

  Future<void> _continue() async {
    FocusScope.of(context).unfocus();
    // Only reachable with an open issue in tour mode.
    if (_steps[_index].issue != null) {
      _update(TourSamples.protocolStep(_draft, _index, _today));
    }
    if (_index < _steps.length - 1) {
      setState(() => _index++);
      return;
    }
    final confirmed = await showReviewSheet(context, _draft.build('review'));
    if (!confirmed || !mounted) return;
    final protocol = AppScope.of(context).protocols.add(_draft);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ProtocolReadyScreen(protocol: protocol),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => StepFlow(
    steps: _steps,
    index: _index,
    segmented: true,
    canLeave: _draft.compound == null,
    onBack: _back,
    onContinue: _continue,
    skipHint: AppScope.of(context).tourMode ? TourSamples.hint : null,
  );
}
