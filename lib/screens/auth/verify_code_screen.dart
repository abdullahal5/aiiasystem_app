import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../state/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_link.dart';
import '../../widgets/code_input.dart';
import '../../widgets/screen_top_bar.dart';
import 'auth_scaffold.dart';

/// Confirms an email address. [onVerified] decides what happens next, so sign
/// up and password reset can both use it.
class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({
    super.key,
    required this.email,
    required this.onVerified,
  });

  final String email;
  final Future<void> Function(BuildContext context) onVerified;

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final _code = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _resendSeconds;
  String? _error;
  bool _busy = false;

  static const _length = 4;
  static const _resendSeconds = 45;

  @override
  void initState() {
    super.initState();
    _code.addListener(_onTyped);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _onTyped() => setState(() {
    if (_code.text.isNotEmpty) _error = null;
  });

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  Future<void> _resend() async {
    setState(_startTimer);
    await AppScope.of(context).auth.sendCode(widget.email);
  }

  Future<void> _verify() async {
    if (_busy) return;
    final services = AppScope.of(context);
    if (_code.text.length < _length) {
      final demoCode = services.auth.demoCode;
      if (!services.tourMode || demoCode == null) return;
      _code.text = demoCode;
    }
    setState(() => _busy = true);
    try {
      await services.auth.verifyCode(email: widget.email, code: _code.text);
      _timer?.cancel();
      if (mounted) await widget.onVerified(context);
    } on AuthException catch (error) {
      _code.clear();
      _error = error.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final demoCode = services.auth.demoCode;
    final canSkip = services.tourMode && demoCode != null;
    final seconds = _secondsLeft.toString().padLeft(2, '0');
    return AuthScaffold(
      topBar: const ScreenTopBar(title: 'Verification code'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'We sent a $_length-digit code to ${widget.email}',
            style: AppText.body.copyWith(color: AppColors.muted),
          ),
          if (demoCode != null)
            Text(
              'Demo: no email is sent. Use code $demoCode.',
              style: AppText.smallStrong,
            ),
          const SizedBox(height: 24),
          CodeInput(
            controller: _code,
            hasError: _error != null,
            onSubmitted: _verify,
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: AppText.small.copyWith(color: AppColors.danger),
              ),
            ),
          ],
          const SizedBox(height: 22),
          Text(
            "Didn't receive the code?",
            textAlign: TextAlign.center,
            style: AppText.small.copyWith(color: AppColors.muted),
          ),
          Center(
            child: _secondsLeft > 0
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'Resend in 00:$seconds',
                      style: AppText.smallStrong.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  )
                : AppLink(
                    label: 'Resend code',
                    style: AppText.smallStrong,
                    onTap: _resend,
                  ),
          ),
          const SizedBox(height: 14),
          AppButton(
            label: 'Continue',
            showArrow: false,
            onPressed: (_code.text.length == _length || canSkip) && !_busy
                ? _verify
                : null,
          ),
        ],
      ),
    );
  }
}
