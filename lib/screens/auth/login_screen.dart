import 'package:flutter/material.dart';

import '../../app.dart';
import '../start.dart';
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
import 'reset_password.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_busy) return;
    final services = AppScope.of(context);
    if (services.tourMode) {
      fillWithSample(_email, Validators.email, TourSamples.profile.email);
      fillWithSample(
        _password,
        Validators.requiredPassword,
        TourSamples.password,
      );
    }
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final profile = await services.auth.signIn(
        email: _email.text,
        password: _password.text,
      );
      services.session.signIn(profile);
      if (services.tourMode && profile.role == UserRole.doctor) {
        DoctorSamples.fillPractice(services);
      }
      if (!mounted) return;
      openStart(Navigator.of(context), services);
    } on AuthException catch (error) {
      if (!mounted) return;
      showAppMessage(context, error.message, tone: MessageTone.error);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            children: [
              const AuthIntro(
                title: 'Welcome back.',
                description: 'Sign in to access your saved protocols',
              ),
              const SizedBox(height: 32),
              AppTextField(
                label: 'Email',
                hint: 'alex@example.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
              ),
              const SizedBox(height: 12),
              PasswordField(
                controller: _password,
                validator: Validators.requiredPassword,
                onSubmitted: (_) => _signIn(),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: AppLink(
                  label: 'Forgot password?',
                  style: AppText.link,
                  onTap: () => startPasswordReset(context, email: _email.text),
                ),
              ),
              const SizedBox(height: 2),
              AppButton(label: 'Sign In', onPressed: _busy ? null : _signIn),
              if (AppScope.of(context).tourMode)
                AppLink(
                  label: 'Sign in as the sample doctor',
                  style: AppText.link,
                  onTap: () {
                    _email.text = DoctorSamples.profile.email;
                    _password.text = TourSamples.password;
                    _signIn();
                  },
                ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    "Don't have an account?",
                    style: AppText.body.copyWith(color: AppColors.muted),
                  ),
                  AppLink(
                    label: 'Sign Up',
                    style: AppText.link.copyWith(fontSize: 16),
                    onTap: () =>
                        Navigator.of(context)
                            .pushReplacementNamed(AppRoutes.role),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
