import 'package:flutter/painting.dart';

import 'app_colors.dart';

abstract final class AppText {
  static TextStyle _inter(
    double size,
    int weight,
    Color color, {
    double? height,
    double spacing = 0,
  }) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    // Inter is bundled as a variable font, so the weight axis is set directly.
    fontVariations: [FontVariation('wght', weight.toDouble())],
    color: color,
    height: height,
    letterSpacing: spacing,
  );

  static final logo = _inter(28, 800, AppColors.primary, spacing: -0.7);
  static final hero = _inter(
    32,
    300,
    AppColors.surface,
    height: 1.2,
    spacing: -1.6,
  );
  static final headline = _inter(
    28,
    400,
    AppColors.ink,
    height: 1.1,
    spacing: -1.4,
  );
  static final headlineBold = _inter(28, 800, AppColors.ink, spacing: -0.7);
  static final eyebrow = _inter(11, 700, AppColors.primary, spacing: 2);
  static final body = _inter(14, 400, AppColors.body, height: 1.6);
  static final cardTitle = _inter(16, 700, AppColors.ink);
  static final cardBody = _inter(
    13,
    400,
    AppColors.body,
    height: 1.55,
    spacing: 0.3,
  );
  static final button = _inter(14, 600, AppColors.surface);
  static final link = _inter(14, 600, AppColors.primary);
  static final caption = _inter(12, 400, AppColors.muted);
  static final fieldLabel = _inter(10, 700, AppColors.label, spacing: 1.5);
  static final fieldInput = _inter(14, 400, AppColors.ink);
  static final fieldLabelStrong = _inter(11, 700, AppColors.body, spacing: 0.6);
  static final fieldValue = _inter(18, 700, AppColors.ink);
  static final fieldValueSmall = _inter(14, 700, AppColors.ink);
  static final sectionTitle = _inter(15, 700, AppColors.ink);
  static final itemTitle = _inter(14, 600, AppColors.ink, height: 1.4);
  static final small = _inter(12, 400, AppColors.body, height: 1.5);
  static final smallStrong = _inter(12, 600, AppColors.primary, height: 1.5);
  static final title = _inter(20, 400, AppColors.ink, spacing: -0.5);
}
