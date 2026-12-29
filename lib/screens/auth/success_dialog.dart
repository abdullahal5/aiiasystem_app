import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';

/// Celebrates, then closes by itself.
Future<void> showSuccessDialog(
  BuildContext context, {
  String title = 'Congratulations!',
  required String message,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _SuccessDialog(title: title, message: message),
  );
}

class _SuccessDialog extends StatefulWidget {
  const _SuccessDialog({required this.title, required this.message});

  final String title;
  final String message;

  @override
  State<_SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<_SuccessDialog> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
      const Duration(milliseconds: 2500),
      () => Navigator.of(context).pop(),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ExcludeSemantics(child: _Badge()),
              const SizedBox(height: 16),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: AppText.fieldValue.copyWith(
                  fontSize: 22,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: AppText.body,
              ),
              const SizedBox(height: 22),
              const SizedBox.square(
                dimension: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge();

  /// Position and radius of each dot around the badge.
  static const _dots = [
    (Offset(14, 58), 14.0),
    (Offset(196, 20), 14.0),
    (Offset(138, 10), 7.0),
    (Offset(70, 10), 3.0),
    (Offset(6, 116), 4.0),
    (Offset(48, 158), 5.0),
    (Offset(180, 168), 8.0),
    (Offset(212, 132), 4.0),
    (Offset(196, 74), 3.0),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 180,
      child: Stack(
        children: [
          for (final (center, radius) in _dots)
            Positioned(
              left: center.dx - radius,
              top: center.dy - radius,
              child: CircleAvatar(
                radius: radius,
                backgroundColor: AppColors.primaryDisabled,
              ),
            ),
          Center(
            child: Container(
              width: 124,
              height: 124,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.primary, Color(0xFF379A90)],
                ),
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 76,
                color: AppColors.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
