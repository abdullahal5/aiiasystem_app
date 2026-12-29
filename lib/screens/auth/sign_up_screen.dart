import 'package:flutter/material.dart';

import '../../app.dart';
import '../../services/auth_service.dart';
import '../../models/user_profile.dart';
import '../../state/app_scope.dart';
import '../../tour/doctor_samples.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../tour/tour_samples.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_link.dart';
import '../../widgets/app_message.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/password_field.dart';
import 'auth_scaffold.dart';
import 'social_buttons.dart';
import 'success_dialog.dart';
import 'verify_code_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.role = UserRole.patient});

  final UserRole role;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final _fields = Listenable.merge([_name, _email, _password]);
  bool _busy = false;

  bool get _isDoctor => widget.role == UserRole.doctor;
  UserProfile get _sample =>
      _isDoctor ? DoctorSamples.profile : TourSamples.profile;
  String get _onboarding =>
      _isDoctor ? AppRoutes.doctorOnboarding : AppRoutes.onboarding;

  bool get _isValid =>
      Validators.name(_name.text) == null &&
      Validators.email(_email.text) == null &&
      Validators.newPassword(_password.text) == null;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_busy) return;
    final services = AppScope.of(context);
    if (services.tourMode) {
      fillWithSample(_name, Validators.name, _sample.name);
      fillWithSample(_email, Validators.email, _sample.email);
      fillWithSample(_password, Validators.newPassword, TourSamples.password);
    }
    if (!_isValid) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final profile = await services.auth.signUp(
        name: _name.text,
        email: _email.text,
        password: _password.text,
        role: widget.role,
      );
      await services.auth.sendCode(profile.email);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VerifyCodeScreen(
            email: profile.email,
            onVerified: (context) async {
              services.session.signIn(profile);
              await showSuccessDialog(
                context,
                message: _isDoctor
                    ? 'Your account is ready. Next, your credentials so we can verify you.'
                    : 'Your account is ready to use. Next, a few questions to set up your profile.',
              );
              if (!context.mounted) return;
              Navigator.of(context)
                  .pushNamedAndRemoveUntil(_onboarding, (_) => false);
            },
          ),
        ),
      );
    } on AuthException catch (error) {
      if (mounted) {
        showAppMessage(context, error.message, tone: MessageTone.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Real Google and Apple accounts need a backend. A tour just moves on.
  void _social(String provider) {
    final services = AppScope.of(context);
    if (!services.tourMode) return showNotReady(context, '$provider sign-in');
    services.session.signIn(_sample);
    Navigator.of(context).pushNamedAndRemoveUntil(_onboarding, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final tour = AppScope.of(context).tourMode;
    return AuthScaffold(
      child: AutofillGroup(
        child: Column(
          children: [
            AuthIntro(
              title: _isDoctor ? 'Create doctor account.' : 'Create account.',
              description: _isDoctor
                  ? 'Verify your credentials and care for your patients.'
                  : 'Save your protocols and track your progress.',
            ),
            const SizedBox(height: 26),
            SocialButtons(
              onGoogle: () => _social('Google'),
              onApple: () => _social('Apple'),
            ),
            const SizedBox(height: 18),
            const OrDivider(),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Full name',
              hint: 'Alex Thompson',
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Email',
              hint: 'alex@example.com',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: 12),
            PasswordField(
              controller: _password,
              isNew: true,
              onSubmitted: (_) => _create(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(Validators.passwordRule, style: AppText.small),
            ),
            const SizedBox(height: 14),
            ListenableBuilder(
              listenable: _fields,
              builder: (_, _) => AppButton(
                label: 'Create secure account',
                onPressed: (_isValid || tour) && !_busy ? _create : null,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Already have an account?',
                  style: AppText.body.copyWith(color: AppColors.muted),
                ),
                AppLink(
                  label: 'Sign In',
                  style: AppText.link.copyWith(fontSize: 16),
                  onTap: () =>
                      Navigator.of(context)
                          .pushReplacementNamed(AppRoutes.login),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
