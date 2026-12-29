import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/dates.dart';
import '../utils/numbers.dart';

typedef TrendPoint = ({DateTime date, double value});
typedef TrendMarker = ({DateTime date, String label});

/// Line chart of one measure over time. Touch or drag to read any point.
class TrendChart extends StatefulWidget {
  const TrendChart({
    super.key,
    required this.points,
    required this.unit,
    this.goal,
    this.markers = const [],
    this.height = 200,
  });

  /// Oldest first. Needs at least two.
  final List<TrendPoint> points;
  final String unit;
  final double? goal;

  /// Dated events such as dose changes. Those outside the range are left out.
  final List<TrendMarker> markers;
  final double height;

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  int? _selected;

  @override
  void didUpdateWidget(TrendChart old) {
    super.didUpdateWidget(old);
    if (old.points.length != widget.points.length) _selected = null;
  }

  void _select(double x, double width) {
    final scale = _Scale(widget.points, widget.goal, Size(width, 1));
    var best = 0;
    for (var i = 1; i < widget.points.length; i++) {
      final distance = (scale.x(widget.points[i].date) - x).abs();
      if (distance < (scale.x(widget.points[best].date) - x).abs()) best = i;
    }
    setState(() => _selected = best);
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    final shown = points[_selected ?? points.length - 1];
    String read(TrendPoint p) =>
        '${formatNumber(p.value, decimals: 1)} ${widget.unit}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          '${read(shown)}  •  ${formatMonthDay(shown.date)}',
          style: AppText.fieldValueSmall,
        ),
        Semantics(
          label:
              'Line chart. From ${read(points.first)} on '
              '${formatMonthDay(points.first.date)} to ${read(points.last)} '
              'on ${formatMonthDay(points.last.date)}.',
          child: LayoutBuilder(
            builder: (context, box) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _select(d.localPosition.dx, box.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  _select(d.localPosition.dx, box.maxWidth),
              child: CustomPaint(
                size: Size(box.maxWidth, widget.height),
                painter: _TrendPainter(
                  points: points,
                  goal: widget.goal,
                  markers: widget.markers,
                  selected: _selected,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Turns dates and values into positions.
class _Scale {
  _Scale(this.points, double? goal, this.size) {
    final values = [for (final p in points) p.value, ?goal];
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final span = math.max(high - low, 0.5);
    step = [
      0.5,
      1.0,
      2.0,
      5.0,
      10.0,
      20.0,
      50.0,
    ].firstWhere((s) => span / s <= 4, orElse: () => 100);
    min = (low / step).floor() * step;
    max = (high / step).ceil() * step;
    if (max - min < step) max = min + step;
  }

  static const _left = 34.0;
  static const _right = 8.0;
  static const _top = 30.0;
  static const _bottom = 22.0;

  final List<TrendPoint> points;
  final Size size;
  late final double step;
  late final double min;
  late double max;

  double get left => _left;
  double get right => size.width - _right;
  double get top => _top;
  double get bottom => size.height - _bottom;

  double x(DateTime date) {
    final total = points.last.date.difference(points.first.date).inMinutes;
    final passed = date.difference(points.first.date).inMinutes;
    return total == 0 ? right : left + (right - left) * passed / total;
  }

  double y(double value) =>
      bottom - (bottom - top) * (value - min) / (max - min);
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.points,
    required this.goal,
    required this.markers,
    required this.selected,
  });

  final List<TrendPoint> points;
  final double? goal;
  final List<TrendMarker> markers;
  final int? selected;

  static final _label = AppText.caption.copyWith(fontSize: 10);

  void _text(
    Canvas canvas,
    String text,
    Offset at, {
    double align = 0,
    TextStyle? style,
    double? maxRight,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style ?? _label),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    var x = at.dx - painter.width * align;
    if (maxRight != null) x = math.min(x, maxRight - painter.width);
    final corner = Offset(x, at.dy - painter.height / 2);
    // Keeps lines from running through the text.
    canvas.drawRect(
      (corner & painter.size).inflate(1),
      Paint()..color = AppColors.surface,
    );
    painter.paint(canvas, corner);
    painter.dispose();
  }

  void _dashed(Canvas canvas, Offset from, Offset to, Paint paint) {
    final length = (to - from).distance;
    final unit = (to - from) / length;
    for (var d = 0.0; d < length; d += 7) {
      canvas.drawLine(
        from + unit * d,
        from + unit * math.min(d + 4, length),
        paint,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = _Scale(points, goal, size);
    final grid = Paint()..color = AppColors.border;
    for (var v = scale.min; v <= scale.max + 0.001; v += scale.step) {
      final y = scale.y(v);
      canvas.drawLine(Offset(scale.left, y), Offset(scale.right, y), grid);
      _text(canvas, formatNumber(v, decimals: 1), Offset(0, y));
    }

    final days = daysBetween(points.first.date, points.last.date);
    final ticks = math.min(4, math.min(points.length, days + 1));
    for (var i = 0; i < ticks; i++) {
      final date = addDays(points.first.date, days * i ~/ (ticks - 1));
      _text(
        canvas,
        i == ticks - 1 ? 'Latest' : formatMonthDay(date),
        Offset(scale.x(date), size.height - 7),
        align: i / (ticks - 1),
      );
    }

    // Labels take turns on two lines, so close markers stay readable.
    final marker = Paint()
      ..color = AppColors.muted
      ..strokeWidth = 1;
    var row = 0;
    for (final item in markers) {
      if (item.date.isBefore(points.first.date)) continue;
      if (item.date.isAfter(points.last.date)) continue;
      final x = scale.x(item.date);
      final y = 7.0 + 13 * (row++ % 2);
      _dashed(canvas, Offset(x, y + 6), Offset(x, scale.bottom), marker);
      _text(canvas, item.label, Offset(x + 3, y), maxRight: size.width);
    }

    if (goal case final goal?) {
      final y = scale.y(goal);
      _dashed(
        canvas,
        Offset(scale.left, y),
        Offset(scale.right, y),
        Paint()
          ..color = AppColors.success
          ..strokeWidth = 1.5,
      );
      _text(
        canvas,
        'Goal ${formatNumber(goal, decimals: 1)}',
        Offset(scale.left + 4, y - 8),
        style: _label.copyWith(color: AppColors.ink),
      );
    }

    final line = Path();
    for (final (i, point) in points.indexed) {
      final (x, y) = (scale.x(point.date), scale.y(point.value));
      i == 0 ? line.moveTo(x, y) : line.lineTo(x, y);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final focus = points[selected ?? points.length - 1];
    final at = Offset(scale.x(focus.date), scale.y(focus.value));
    if (selected != null) {
      canvas.drawLine(
        Offset(at.dx, scale.top),
        Offset(at.dx, scale.bottom),
        Paint()..color = AppColors.primaryDisabled,
      );
    }
    canvas
      ..drawCircle(at, 7, Paint()..color = AppColors.surface)
      ..drawCircle(at, 5, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.points != points ||
      old.goal != goal ||
      old.markers != markers ||
      old.selected != selected;
}
