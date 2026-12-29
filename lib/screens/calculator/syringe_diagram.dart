import 'package:flutter/material.dart';

import '../../models/vial.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/numbers.dart';

/// Drawing of a U-100 syringe filled to [units].
class SyringeDiagram extends StatelessWidget {
  const SyringeDiagram({super.key, required this.units, required this.size});

  final double units;
  final SyringeSize size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Syringe filled to ${formatNumber(units, decimals: 1)} '
          'of ${size.capacityUnits} units',
      child: SizedBox(
        height: 84,
        width: double.infinity,
        child: CustomPaint(painter: _SyringePainter(units, size.capacityUnits)),
      ),
    );
  }
}

class _SyringePainter extends CustomPainter {
  const _SyringePainter(this.units, this.capacity);

  final double units;
  final int capacity;

  @override
  void paint(Canvas canvas, Size size) {
    final barrel = Rect.fromLTRB(26, 30, size.width - 56, 74);
    final shape = RRect.fromRectAndRadius(barrel, const Radius.circular(8));
    final middle = barrel.center.dy;
    // The first and last marks sit slightly inside the barrel.
    final zero = barrel.left + 8;
    final span = barrel.width - 18;
    double xOf(num units) => zero + span * units / capacity;
    final mark = xOf(units.clamp(0, capacity));

    final metal = Paint()
      ..color = AppColors.muted
      ..strokeWidth = 2;
    canvas
      ..drawLine(Offset(0, middle), Offset(barrel.left, middle), metal)
      ..drawRect(
        Rect.fromLTRB(8, middle - 13, barrel.left - 2, middle + 13),
        metal,
      )
      ..drawLine(
        Offset(barrel.right, middle),
        Offset(size.width, middle),
        metal,
      )
      ..drawRRect(shape, Paint()..color = AppColors.surface)
      ..save()
      ..clipRRect(shape)
      ..drawRect(
        Rect.fromLTRB(barrel.left, barrel.top, mark, barrel.bottom),
        Paint()
          ..shader = const LinearGradient(
            colors: [AppColors.mint, AppColors.accentLight],
          ).createShader(barrel),
      )
      ..restore()
      ..drawRRect(
        shape,
        Paint()
          ..color = AppColors.controlBorder
          ..style = PaintingStyle.stroke,
      );

    final tick = Paint()..color = AppColors.muted;
    for (var i = 0; i <= 20; i++) {
      final x = xOf(capacity * i / 20);
      canvas.drawLine(
        Offset(x, barrel.top),
        Offset(x, barrel.top + (i % 5 == 0 ? 15 : 8)),
        tick,
      );
    }
    canvas.drawLine(
      Offset(mark, barrel.top - 5),
      Offset(mark, barrel.bottom + 5),
      Paint()
        ..color = AppColors.primary
        ..strokeWidth = 2.5,
    );

    for (var quarter = 0; quarter <= 4; quarter++) {
      final value = capacity * quarter / 4;
      final x = xOf(value);
      // Leaves room for the highlighted label.
      if ((x - mark).abs() < 26) continue;
      _label(canvas, x, formatNumber(value, decimals: 1), AppText.caption);
    }
    _label(
      canvas,
      mark,
      formatNumber(units, decimals: 1),
      AppText.smallStrong.copyWith(height: 1.2),
    );
  }

  void _label(Canvas canvas, double x, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, Offset(x - painter.width / 2, 4))
      ..dispose();
  }

  @override
  bool shouldRepaint(_SyringePainter old) =>
      old.units != units || old.capacity != capacity;
}
