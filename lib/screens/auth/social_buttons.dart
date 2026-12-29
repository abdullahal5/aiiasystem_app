import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';

class SocialButtons extends StatelessWidget {
  const SocialButtons({
    super.key,
    required this.onGoogle,
    required this.onApple,
  });

  final VoidCallback onGoogle;
  final VoidCallback onApple;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        _SocialButton(
          label: 'Continue with Google',
          logo: const CustomPaint(
            size: Size.square(18),
            painter: _GoogleLogoPainter(),
          ),
          background: AppColors.surface,
          foreground: AppColors.ink,
          onPressed: onGoogle,
        ),
        _SocialButton(
          label: 'Continue with Apple',
          logo: const Icon(Icons.apple, size: 24, color: AppColors.surface),
          background: AppColors.ink,
          foreground: AppColors.surface,
          onPressed: onApple,
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.logo,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final Widget logo;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size.fromHeight(52),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: [
          logo,
          Flexible(
            child: Text(
              label,
              style: AppText.button.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final ring = (Offset.zero & size).deflate(stroke / 2);
    void arc(Color color, double fromDegrees, double sweepDegrees) =>
        canvas.drawArc(
          ring,
          fromDegrees * math.pi / 180,
          sweepDegrees * math.pi / 180,
          false,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke,
        );
    arc(const Color(0xFFEA4335), 200, 115);
    arc(const Color(0xFFFBBC05), 150, 50);
    arc(const Color(0xFF34A853), 45, 105);
    arc(const Color(0xFF4285F4), 0, 45);
    canvas.drawRect(
      Rect.fromLTRB(
        size.width / 2,
        (size.height - stroke) / 2,
        size.width,
        (size.height + stroke) / 2,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(_GoogleLogoPainter old) => false;
}
