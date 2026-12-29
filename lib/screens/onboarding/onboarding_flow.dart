import 'package:flutter/material.dart';

import '../../app.dart';
import '../../models/birth_date.dart';
import '../../models/body_metrics.dart';
import '../../models/body_side.dart';
import '../../models/emergency_contact.dart';
import '../../models/medical_history.dart';
import '../../models/patient_intake.dart';
import '../../models/tracking_goal.dart';
import '../../services/photo_picker.dart';
import '../../state/app_scope.dart';
import '../../tour/tour_samples.dart';
import '../../widgets/screen_heading.dart';
import '../../widgets/step_flow.dart';
import '../navigation.dart';
import 'age_step.dart';
import 'contact_step.dart';
import 'first_protocol_step.dart';
import 'goal_step.dart';
import 'medical_step.dart';
import 'metrics_step.dart';
import 'photos_step.dart';

/// Holds the patient's answers and moves between pages. Answers stay in memory
/// only; nothing is stored on the device or sent.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    this.photoPicker = const DevicePhotoPicker(),
    this.now = DateTime.now,
  });

  final PhotoPicker photoPicker;
  final DateTime Function() now;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _index = 0;

  BirthDate _birthDate = const BirthDate();
  bool _accepted = false;
  TrackingGoal? _goal;
  BodyMetrics _metrics = const BodyMetrics();
  Map<BodySide, String> _photos = const {};
  MedicalHistory _history = const MedicalHistory();
  EmergencyContact _contact = const EmergencyContact();

  String? get _ageIssue {
    if (!_birthDate.isComplete) return 'Select your date of birth';
    if (!_birthDate.isAdult(widget.now())) return 'This app is for adults only';
    if (!_accepted) return 'Confirm the statement above to continue';
    return null;
  }

  List<FlowStep> get _steps => [
    FlowStep(
      number: 1,
      heading: const ScreenHeading(
        eyebrow: 'Before we begin',
        title: 'Confirm you are 18 or older.',
        description:
            'We use your date of birth only to confirm eligibility and '
            'personalize measurements.',
      ),
      issue: _ageIssue,
      body: AgeStep(
        today: widget.now(),
        birthDate: _birthDate,
        onBirthDateChanged: (value) => setState(() => _birthDate = value),
        accepted: _accepted,
        onAcceptedChanged: (value) => setState(() => _accepted = value),
      ),
    ),
    FlowStep(
      number: 2,
      heading: const ScreenHeading(
        eyebrow: 'Your journey',
        title: 'What would you like to track?',
        description:
            'This sets up the right starting experience. You can change it '
            'later.',
      ),
      issue: _goal == null ? 'Choose what you want to track' : null,
      body: GoalStep(
        goal: _goal,
        onChanged: (value) => setState(() => _goal = value),
      ),
    ),
    FlowStep(
      number: 3,
      heading: const ScreenHeading(
        eyebrow: 'About you',
        title: 'Set your starting point.',
        description:
            'These values power your progress view and can be updated anytime.',
      ),
      note: 'Tap a value to enter it, or hold + and − to change it quickly',
      body: MetricsStep(
        metrics: _metrics,
        onChanged: (value) => setState(() => _metrics = value),
      ),
    ),
    FlowStep(
      number: 3,
      heading: const ScreenHeading(
        eyebrow: 'About you',
        title: 'Track Your Physical Progress',
        description:
            'Add front, back, and side photos to see how your body changes.',
      ),
      note: 'Photos are optional',
      body: PhotosStep(
        photos: _photos,
        picker: widget.photoPicker,
        onChanged: (value) {
          if (mounted) setState(() => _photos = value);
        },
      ),
    ),
    FlowStep(
      number: 4,
      heading: const ScreenHeading(
        eyebrow: 'About you',
        title: 'Medical History & Contraindications',
        description:
            'Critical safety screening to verify peptide suitability and '
            'prevent adverse interactions.',
      ),
      issue: _history.issue,
      body: MedicalStep(
        history: _history,
        onChanged: (value) => setState(() => _history = value),
      ),
    ),
    FlowStep(
      number: 5,
      heading: const ScreenHeading(
        eyebrow: 'About you',
        title: 'Emergency Contact Information',
        description: 'Add someone who can be reached in an emergency.',
      ),
      issue: _contact.issue,
      body: ContactStep(
        contact: _contact,
        onChanged: (value) => setState(() => _contact = value),
      ),
    ),
    FlowStep(
      number: 6,
      buttonLabel: null,
      body: FirstProtocolStep(
        onSetUp: () => _finish(then: openProtocolSetup),
        onCalculator: () => _finish(
          then: (navigator) => openCalculator(navigator, widget.now()),
        ),
        onSkip: _finish,
      ),
    ),
  ];

  void _goTo(int index) {
    FocusScope.of(context).unfocus();
    setState(() => _index = index);
  }

  void _continue() {
    // Only reachable with an open issue in tour mode.
    if (_steps[_index].issue != null) _useSamples();
    _goTo(_index + 1);
  }

  /// Completes whatever is still missing up to here.
  void _useSamples() {
    if (!_birthDate.isAdult(widget.now())) _birthDate = TourSamples.birthDate;
    _accepted = true;
    if (_index >= 1) _goal ??= TourSamples.goal;
    if (_index >= 4) _history = TourSamples.history(_history);
    if (_index >= 5 && _contact.issue != null) _contact = TourSamples.contact;
  }

  void _back() {
    if (_index > 0) return _goTo(_index - 1);
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      // Right after sign up there is nothing behind this screen.
      navigator.pushReplacementNamed(AppRoutes.welcome);
    }
  }

  /// Saves the answers and opens Home, then optionally another screen on top.
  void _finish({void Function(NavigatorState navigator)? then}) {
    final services = AppScope.of(context);
    services.session.saveIntake(
      PatientIntake(
        goal: _goal!,
        metrics: _metrics,
        photos: _photos,
        history: _history,
        contact: _contact,
      ),
    );
    services.checkIns.logWeight(_metrics.currentKg);
    final navigator = Navigator.of(context)
      ..pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    then?.call(navigator);
  }

  @override
  Widget build(BuildContext context) => StepFlow(
    steps: _steps,
    index: _index,
    canLeave: Navigator.of(context).canPop(),
    onBack: _back,
    onContinue: _continue,
    skipHint: AppScope.of(context).tourMode ? TourSamples.hint : null,
  );
}
