import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../theme/app_text.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/screen_heading.dart';

class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 38, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ScreenHeading(
                  eyebrow: 'Start your journey',
                  title: 'Choose Your Role',
                  description:
                      'Select your account type to access personalized '
                      'clinical protocols, telemetry tracking, or provider '
                      'management tools.',
                ),
                const SizedBox(height: 34),
                _RoleCard(
                  title: 'Patient',
                  description:
                      'Track peptide titration, log meals & vitals, sync '
                      'wearables, review biomarker bloodwork, and consult '
                      'directly with your care team.',
                  highlighted: true,
                  onContinue: () =>
                      Navigator.of(context).pushNamed(AppRoutes.signUp),
                ),
                const SizedBox(height: 20),
                _RoleCard(
                  title: 'Doctor',
                  description:
                      'Monitor assigned patient cohorts, titrate GLP-1/peptide '
                      'dosages, order lab requisitions, and review '
                      'asynchronous telemedicine telemetries.',
                  onContinue: () =>
                      Navigator.of(context).pushNamed(AppRoutes.doctorSignUp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.description,
    required this.onContinue,
    this.highlighted = false,
  });

  final String title;
  final String description;
  final VoidCallback onContinue;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(15, 18, 15, 16),
      radius: 20,
      selected: highlighted,
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.cardTitle),
          const SizedBox(height: 8),
          Text(description, style: AppText.cardBody),
          const SizedBox(height: 20),
          AppButton(
            label: 'Continue as $title',
            outlined: !highlighted,
            elevated: highlighted,
            onPressed: onContinue,
          ),
        ],
      ),
    );
  }
}
