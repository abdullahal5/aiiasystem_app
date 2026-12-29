import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_button.dart';
import 'app_message.dart';

/// Asks before something important. Uses the same tones as [showAppMessage].
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final tone = destructive ? MessageTone.error : MessageTone.info;
  final confirmed = await showDialog<bool>(
    context: context,
    barrierColor: AppColors.night.withValues(alpha: 0.45),
    builder: (context) => Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: tone.surface,
              child: Icon(
                destructive
                    ? Icons.warning_amber_rounded
                    : Icons.help_outline_rounded,
                size: 28,
                color: tone.color,
              ),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: AppText.fieldValue),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: AppText.body),
            const SizedBox(height: 22),
            AppButton(
              label: confirmLabel,
              showArrow: false,
              color: destructive ? AppColors.danger : AppColors.primary,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: cancelLabel,
              showArrow: false,
              outlined: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    ),
  );
  return confirmed ?? false;
}
