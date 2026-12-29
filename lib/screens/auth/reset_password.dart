import 'package:flutter/material.dart';

import '../../app.dart';
import '../../services/auth_service.dart';
import '../../state/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../tour/tour_samples.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_message.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/password_field.dart';
import '../../widgets/screen_top_bar.dart';
import 'auth_scaffold.dart';
import 'success_dialog.dart';
import 'verify_code_screen.dart';

/// Email, then code, then new password, then back to login.
void startPasswordReset(BuildContext context, {String email = ''}) {
  final navigator = Navigator.of(context);
  void push(Widget screen) =>
      navigator.push(MaterialPageRoute<void>(builder: (_) => screen));

  push(
    ForgotPasswordScreen(
      email: email,
      onCodeSent: (email) => push(
        VerifyCodeScreen(
          email: email,
          onVerified: (_) async => navigator.pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => NewPasswordScreen(email: email),
            ),
          ),
        ),
      ),
    ),
  );
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.email,
    required this.onCodeSent,
  });

  final String email;
  final ValueChanged<String> onCodeSent;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (AppScope.of(context).tourMode) {
      fillWithSample(_email, Validators.email, TourSamples.profile.email);
    }
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim();
    try {
      await AppScope.of(context).auth.sendCode(email);
      if (mounted) widget.onCodeSent(email);
    } on AuthException catch (error) {
      if (mounted) {
        showAppMessage(context, error.message, tone: MessageTone.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      topBar: const ScreenTopBar(title: 'Forgot password'),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Enter your account email and we will send you a code.',
              style: AppText.body.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Email',
              hint: 'alex@example.com',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
              onSubmitted: (_) => _send(),
            ),
            const SizedBox(height: 20),
            AppButton(label: 'Send code', onPressed: _send),
          ],
        ),
      ),
    );
  }
}

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key, required this.email});

  final String email;

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    if (AppScope.of(context).tourMode) {
      fillWithSample(_password, Validators.newPassword, TourSamples.password);
      if (_confirm.text.isEmpty) _confirm.text = _password.text;
    }
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await AppScope.of(context).auth
          .resetPassword(email: widget.email, password: _password.text);
      if (!mounted) return;
      await showSuccessDialog(
        context,
        title: 'Password updated',
        message: 'You can now sign in with your new password.',
      );
      if (!mounted) return;
      Navigator.of(context).popUntil(ModalRoute.withName(AppRoutes.login));
    } on AuthException catch (error) {
      if (!mounted) return;
      showAppMessage(context, error.message, tone: MessageTone.error);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      topBar: const ScreenTopBar(title: 'Set new password'),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PasswordField(
              label: 'New password',
              controller: _password,
              isNew: true,
              textInputAction: TextInputAction.next,
              validator: Validators.newPassword,
            ),
            const SizedBox(height: 12),
            PasswordField(
              label: 'Confirm new password',
              controller: _confirm,
              isNew: true,
              validator: (value) =>
                  value == _password.text ? null : 'Passwords do not match',
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 8),
            Text(Validators.passwordRule, style: AppText.small),
            const SizedBox(height: 20),
            AppButton(
              label: 'Save password',
              showArrow: false,
              onPressed: _busy ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
