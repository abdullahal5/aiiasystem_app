import 'package:flutter/material.dart';

import '../app_info.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Brand lockup combining the calibrated-droplet [AppLogoMark] and wordmark.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.onDark = false,
    this.stacked = false,
    this.markSize,
  });

  /// Uses high-contrast light typography for dark backgrounds.
  final bool onDark;

  /// Places the mark above the wordmark (for splash/hero lockups).
  final bool stacked;

  /// Overrides the icon tile dimension.
  final double? markSize;

  @override
  Widget build(BuildContext context) {
    final size = markSize ?? (stacked ? 88.0 : 38.0);
    final wordmarkStyle = AppText.logo.copyWith(
      color: onDark ? AppColors.surface : AppColors.ink,
      fontSize: stacked ? 34 : 26,
      letterSpacing: stacked ? -1.0 : -0.7,
      height: 1.0,
    );
    final mark = AppLogoMark(size: size, onDark: onDark);
    final wordmark = Text(AppInfo.name, style: wordmarkStyle);

    if (stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [mark, const SizedBox(height: 18), wordmark],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [mark, const SizedBox(width: 11), wordmark],
    );
  }
}

/// Standalone vector brand mark matching the native iOS/Android launcher icon.
class AppLogoMark extends StatelessWidget {
  const AppLogoMark({super.key, this.size = 40, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.24;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: onDark
                ? Colors.black.withValues(alpha: 0.28)
                : AppColors.primary.withValues(alpha: 0.16),
            blurRadius: size * 0.24,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CustomPaint(
          size: Size.square(size),
          painter: const _TitraMarkPainter(),
        ),
      ),
    );
  }
}

class _TitraMarkPainter extends CustomPainter {
  const _TitraMarkPainter();

  static Path _dropletPath(double s) {
    final cx = s * 0.50;
    final topY = s * 0.20;
    final bottomY = s * 0.80;
    final halfW = s * 0.24;
    final h = bottomY - topY;
    final tipR = halfW * 0.055;

    return Path()
      ..moveTo(cx - tipR * 0.82, topY + tipR * 0.9)
      ..quadraticBezierTo(
        cx,
        topY - tipR * 0.35,
        cx + tipR * 0.82,
        topY + tipR * 0.9,
      )
      ..cubicTo(
        cx + halfW * 0.30,
        topY + h * 0.21,
        cx + halfW,
        topY + h * 0.415,
        cx + halfW,
        topY + h * 0.625,
      )
      ..cubicTo(
        cx + halfW,
        topY + h * 0.85,
        cx + halfW * 0.56,
        bottomY,
        cx,
        bottomY,
      )
      ..cubicTo(
        cx - halfW * 0.56,
        bottomY,
        cx - halfW,
        topY + h * 0.85,
        cx - halfW,
        topY + h * 0.625,
      )
      ..cubicTo(
        cx - halfW,
        topY + h * 0.415,
        cx - halfW * 0.30,
        topY + h * 0.21,
        cx - tipR * 0.82,
        topY + tipR * 0.9,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Offset.zero & size;

    // Deep teal-to-night gradient backdrop matching the native launcher icon.
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-0.76, -1.0),
        end: Alignment(0.76, 1.0),
        stops: [0.0, 0.50, 1.0],
        colors: [Color(0xFF14776E), Color(0xFF0D4643), AppColors.night],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Subtle ambient mint glow behind the droplet.
    final haloPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.10),
        radius: 0.55,
        colors: [
          AppColors.accent.withValues(alpha: 0.30),
          AppColors.accent.withValues(alpha: 0.08),
          AppColors.accent.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, haloPaint);

    // Top-left luminous sheen.
    final sheenPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.80, -0.90),
        radius: 0.62,
        colors: [
          AppColors.accentLight.withValues(alpha: 0.18),
          AppColors.accentLight.withValues(alpha: 0.0),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, sheenPaint);

    // Offscreen layer so the 3 titration notches cut cleanly through the
    // droplet and reveal the smooth background gradient underneath.
    final drop = _dropletPath(s);
    canvas.saveLayer(rect, Paint());

    final dropPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-0.28, -0.60),
        end: Alignment(0.32, 0.60),
        stops: [0.0, 0.28, 0.72, 1.0],
        colors: [
          Color(0xFFD8FDF5),
          AppColors.accentLight,
          AppColors.accent,
          Color(0xFF16A092),
        ],
      ).createShader(rect);
    canvas.drawPath(drop, dropPaint);

    canvas.save();
    canvas.clipPath(drop);
    final specPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.24, -0.04),
        radius: 0.22,
        colors: [
          Colors.white.withValues(alpha: 0.42),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, specPaint);
    canvas.restore();

    // Graduated short–long–short calibration ticks from the right edge.
    final notchH = s * 0.036;
    final notchRadius = Radius.circular(notchH / 2);
    final clearPaint = Paint()..blendMode = BlendMode.clear;
    const ticks = [(0.565, 0.475), (0.475, 0.585), (0.565, 0.695)];
    for (final (left, centerY) in ticks) {
      final tickRect = Rect.fromLTWH(
        s * left,
        s * centerY - notchH / 2,
        s * 0.32,
        notchH,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(tickRect, notchRadius),
        clearPaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
