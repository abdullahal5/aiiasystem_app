import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../state/app_scope.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../tour/doctor_samples.dart';
import '../../../widgets/step_flow.dart';
import '../../start.dart';

/// Confirms that the application was sent.
class SubmittedScreen extends StatelessWidget {
  const SubmittedScreen({super.key});

  void _open(BuildContext context) {
    final services = AppScope.of(context);
    // A tour does not wait for the review.
    if (services.tourMode) DoctorSamples.fillPractice(services);
    openStart(Navigator.of(context), services);
  }

  @override
  Widget build(BuildContext context) {
    final tour = AppScope.of(context).tourMode;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.mintSurface,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        const ExcludeSemantics(child: _Illustration()),
                        const SizedBox(height: 34),
                        Semantics(
                          header: true,
                          child: Text(
                            'Thank You',
                            style: AppText.headline.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Your information has been submitted for '
                          'verification',
                          textAlign: TextAlign.center,
                          style: AppText.itemTitle,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Our team will review your documents and '
                          'professional details. You will be notified within '
                          '1 to 3 business days.',
                          textAlign: TextAlign.center,
                          style: AppText.body,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              FlowFooter(
                label: 'Go to Dashboard',
                message: tour
                    ? 'Tour mode: opens with approval and sample patients'
                    : null,
                onPressed: () => _open(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 180,
      decoration: const BoxDecoration(
        color: Color(0xFFB9DDD8),
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 36,
            left: 48,
            child: Transform.rotate(
              angle: -0.35,
              child: _sheet(const Color(0xFF3B82F6)),
            ),
          ),
          Positioned(top: 34, right: 50, child: _sheet(AppColors.surface)),
          const Positioned(
            bottom: 28,
            child: Icon(
              Icons.folder_rounded,
              size: 108,
              color: Color(0xFFFFB347),
            ),
          ),
          const Positioned(
            bottom: 34,
            right: 34,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.success,
              child: Icon(Icons.check_rounded, size: 20, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _sheet(Color color) => Container(
    width: 46,
    height: 60,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Column(
      spacing: 5,
      children: [
        for (var i = 0; i < 3; i++)
          Container(height: 3, color: AppColors.track),
      ],
    ),
  );
}
