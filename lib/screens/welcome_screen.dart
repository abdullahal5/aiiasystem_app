import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import 'start.dart';
import '../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../tour/doctor_samples.dart';
import '../tour/tour_samples.dart';
import '../widgets/app_button.dart';
import '../widgets/app_link.dart';
import '../widgets/app_logo.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const _Backdrop(),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: const Padding(
                      padding: EdgeInsets.fromLTRB(30, 30, 30, 44),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppLogo(onDark: true),
                          Padding(
                            padding: EdgeInsets.only(top: 40),
                            child: _Content(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Photo with a dark fade. Until `assets/images/welcome_bg.jpg` is added, a
/// gradient in the photo's colors is shown instead.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/welcome_bg.jpg',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF8A8683),
                  Color(0xFF7F9792),
                  Color(0xFF3F7F76),
                ],
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.35, 0.7, 1],
              colors: [
                AppColors.night.withValues(alpha: 0.1),
                AppColors.night.withValues(alpha: 0.25),
                AppColors.night.withValues(alpha: 0.94),
                AppColors.night,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content();

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Tagline(),
        const SizedBox(height: 16),
        Text.rich(
          TextSpan(
            text: 'Master your protocol\nwith ',
            children: [
              TextSpan(
                text: 'absolute precision.',
                style: AppText.hero.copyWith(color: AppColors.accentLight),
              ),
            ],
          ),
          style: AppText.hero,
        ),
        const SizedBox(height: 14),
        Text(
          'Effortlessly track doses, injection sites, and body progress in '
          'one secure platform.',
          style: AppText.body.copyWith(color: AppColors.onNightBody),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: 'Get started',
          elevated: true,
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.role),
        ),
        const SizedBox(height: 8),
        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Already have an account?',
                style: AppText.caption.copyWith(color: AppColors.onNightMuted),
              ),
              AppLink(
                label: 'Log in',
                style: AppText.caption.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation('wght', 700)],
                ),
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.login),
              ),
            ],
          ),
        ),
        if (services.tourMode) const _TourLinks(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shield_outlined,
              size: 13,
              color: AppColors.onNightFaint,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Tracking and calculation support only',
                style: AppText.caption.copyWith(color: AppColors.onNightFaint),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Opens either side of the app with sample data.
class _TourLinks extends StatelessWidget {
  const _TourLinks();

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final style = AppText.link.copyWith(color: AppColors.accentLight);
    return Center(
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.center,
        spacing: 6,
        children: [
          Text(
            'Quick tour:',
            style: AppText.caption.copyWith(color: AppColors.onNightMuted),
          ),
          AppLink(
            label: 'Patient app',
            style: style,
            onTap: () {
              TourSamples.seed(services);
              openStart(Navigator.of(context), services);
            },
          ),
          AppLink(
            label: 'Doctor app',
            style: style,
            onTap: () {
              DoctorSamples.seed(services);
              openStart(Navigator.of(context), services);
            },
          ),
        ],
      ),
    );
  }
}

class _Tagline extends StatelessWidget {
  const _Tagline();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 5, 16, 5),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(radius: 12, backgroundColor: AppColors.accent),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              'Smart GLP-1 & Peptide Companion',
              style: AppText.caption.copyWith(
                color: AppColors.mint,
                fontWeight: FontWeight.w600,
                fontVariations: const [FontVariation('wght', 600)],
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
