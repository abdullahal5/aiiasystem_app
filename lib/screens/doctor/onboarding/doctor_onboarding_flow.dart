import 'package:flutter/material.dart';

import '../../../app.dart';
import '../../../models/doctor/doctor_application.dart';
import '../../../models/user_profile.dart';
import '../../../services/document_picker.dart';
import '../../../services/photo_picker.dart';
import '../../../state/app_scope.dart';
import '../../../tour/doctor_samples.dart';
import '../../../tour/tour_samples.dart';
import '../../../widgets/screen_heading.dart';
import '../../../widgets/step_flow.dart';
import '../../start.dart';
import 'documents_step.dart';
import 'introduction_step.dart';
import 'license_step.dart';
import 'practice_step.dart';
import 'professional_step.dart';
import 'progress_timeline.dart';

/// Collects a doctor's application and submits it for verification.
class DoctorOnboardingFlow extends StatefulWidget {
  const DoctorOnboardingFlow({
    super.key,
    this.photoPicker = const DevicePhotoPicker(),
    this.documentPicker = const DeviceDocumentPicker(),
  });

  final PhotoPicker photoPicker;
  final DocumentPicker documentPicker;

  @override
  State<DoctorOnboardingFlow> createState() => _DoctorOnboardingFlowState();
}

class _DoctorOnboardingFlowState extends State<DoctorOnboardingFlow> {
  late final _services = AppScope.of(context);
  int _index = 0;

  late DoctorApplication _application = DoctorApplication(
    professional: ProfessionalInfo(name: _services.session.profile?.name ?? ''),
  );

  void _update(DoctorApplication Function(DoctorApplication current) change) {
    if (mounted) setState(() => _application = change(_application));
  }

  List<FlowStep> get _steps {
    final today = _services.now();
    final app = _application;
    return [
      const FlowStep(
        heading: ScreenHeading(
          eyebrow: 'Before we begin',
          title: 'Join as a Doctor',
          description:
              'Provide your professional information to get verified and '
              'start helping patients.',
        ),
        body: ProgressTimeline(done: 1),
      ),
      FlowStep(
        number: 1,
        heading: const ScreenHeading(
          title: 'Professional Information',
          description: 'Tell us about your medical background.',
        ),
        issue: app.professional.issue(today),
        body: ProfessionalStep(
          info: app.professional,
          today: today,
          onChanged: (v) => _update((a) => a.copyWith(professional: v)),
        ),
      ),
      FlowStep(
        number: 2,
        heading: const ScreenHeading(
          title: 'License & Registration',
          description: 'We check these details with the issuing authority.',
        ),
        issue: app.license.issue(today),
        body: LicenseStep(
          license: app.license,
          today: today,
          onChanged: (v) => _update((a) => a.copyWith(license: v)),
        ),
      ),
      FlowStep(
        number: 3,
        heading: const ScreenHeading(
          title: 'Upload Documents',
          description:
              'Upload clear photos or scanned copies of your documents. '
              'Accepted formats: JPG, PNG, PDF.',
        ),
        issue: app.documents.issue,
        body: DocumentsStep(
          documents: app.documents,
          photos: widget.photoPicker,
          files: widget.documentPicker,
          onChanged: (v) => _update((a) => a.copyWith(documents: v)),
        ),
      ),
      FlowStep(
        number: 4,
        heading: const ScreenHeading(
          title: 'Clinic or Hospital',
          description: 'Where do you see your patients?',
        ),
        issue: app.practice.issue,
        body: PracticeStep(
          practice: app.practice,
          others: app.otherPractices,
          onChanged: (v) => _update((a) => a.copyWith(practice: v)),
          onOthersChanged: (v) => _update((a) => a.copyWith(otherPractices: v)),
        ),
      ),
      FlowStep(
        number: 5,
        heading: const ScreenHeading(
          title: 'Profile Photo & Intro',
          description:
              'Add a professional photo and a short introduction about '
              'yourself.',
        ),
        issue: app.introductionIssue,
        note: app.photoPath == null ? 'You can add a photo later' : null,
        buttonLabel: 'Submit for Verification',
        body: IntroductionStep(
          initials: initialsOf(app.professional.name),
          photoPath: app.photoPath,
          introduction: app.introduction,
          picker: widget.photoPicker,
          onPhotoChanged: (v) => _update((a) => a.withPhoto(v)),
          onIntroductionChanged: (v) =>
              _update((a) => a.copyWith(introduction: v)),
        ),
      ),
    ];
  }

  void _goTo(int index) {
    FocusScope.of(context).unfocus();
    setState(() => _index = index);
  }

  void _continue() {
    // Only reachable with an open issue in tour mode.
    if (_steps[_index].issue != null) _useSample();
    if (_index < _steps.length - 1) return _goTo(_index + 1);
    _services.doctor.account.submit(_application);
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.doctorSubmitted, (_) => false);
  }

  /// Completes what is missing on this page.
  void _useSample() {
    final app = _application;
    _application = switch (_index) {
      1 => app.copyWith(
        professional: DoctorSamples.professional(
          app.professional,
          _services.now(),
        ),
      ),
      2 => app.copyWith(
        license: DoctorSamples.license(app.license, _services.now()),
      ),
      3 => app.copyWith(documents: DoctorSamples.documents(app.documents)),
      4 => app.copyWith(practice: DoctorSamples.practiceFrom(app.practice)),
      _ => app.copyWith(introduction: DoctorSamples.introduction),
    };
  }

  void _back() {
    if (_index > 0) return _goTo(_index - 1);
    final navigator = Navigator.of(context);
    // Right after sign up there is nothing behind this screen.
    navigator.canPop() ? navigator.pop() : signOut(navigator, _services);
  }

  @override
  Widget build(BuildContext context) => StepFlow(
    steps: _steps,
    index: _index,
    canLeave: Navigator.of(context).canPop(),
    onBack: _back,
    onContinue: _continue,
    skipHint: _services.tourMode ? TourSamples.hint : null,
  );
}
