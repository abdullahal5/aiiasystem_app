import 'package:flutter/material.dart';

import '../../../models/doctor/health_data.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../utils/numbers.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/info_banner.dart';
import '../../../widgets/panel_card.dart';
import '../../../widgets/status_pill.dart';

/// One day of eating within its week. Tap a bar to see another day.
class NutritionCard extends StatefulWidget {
  const NutritionCard({super.key, required this.log});

  final NutritionLog log;

  @override
  State<NutritionCard> createState() => _NutritionCardState();
}

class _NutritionCardState extends State<NutritionCard> {
  late int _selected = widget.log.days.length - 1;

  @override
  Widget build(BuildContext context) {
    final log = widget.log;
    final day = log.days[_selected];
    final left = log.targetKcal - day.kcal;
    final isLatest = _selected == log.days.length - 1;
    return AppCard(
      radius: 20,
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          SectionLabel(
            isLatest
                ? 'Daily calories'
                : '${weekdayShort(day.date.weekday)}, ${formatMonthDay(day.date)}',
            trailing: StatusPill(
              label:
                  '${formatThousands(left.abs())} kcal '
                  '${left >= 0 ? 'left' : 'over'}',
              color: left >= 0 ? AppColors.primary : AppColors.warning,
              background: left >= 0
                  ? AppColors.mintSurface
                  : AppColors.warningSurface,
            ),
          ),
          _Intake(kcal: day.kcal, target: log.targetKcal),
          Row(
            spacing: 8,
            children: [
              for (final macro in Macro.values)
                Expanded(
                  child: _MacroCard(
                    label: macro.label,
                    grams: day.grams[macro] ?? 0,
                    target: log.targetGrams[macro] ?? 0,
                  ),
                ),
            ],
          ),
          _WeekBars(
            log: log,
            selected: _selected,
            onSelected: (index) => setState(() => _selected = index),
          ),
          InfoBanner(
            icon: Icons.insights_rounded,
            title: 'Protein: ${day.percentOf(Macro.protein)}% of calories',
            message: 'Enough protein helps protect muscle while losing weight.',
          ),
        ],
      ),
    );
  }
}

class _Intake extends StatelessWidget {
  const _Intake({required this.kcal, required this.target});

  final int kcal;
  final int target;

  @override
  Widget build(BuildContext context) {
    final share = kcal / target;
    return AppCard(
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Eaten', style: AppText.small),
                FittedBox(
                  child: Text.rich(
                    TextSpan(
                      text: formatThousands(kcal),
                      children: [
                        TextSpan(
                          text: ' / ${formatThousands(target)} kcal',
                          style: AppText.body,
                        ),
                      ],
                    ),
                    style: AppText.fieldValue.copyWith(fontSize: 24),
                  ),
                ),
              ],
            ),
          ),
          SizedBox.square(
            dimension: 58,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ExcludeSemantics(
                  child: CircularProgressIndicator(
                    value: share.clamp(0, 1),
                    strokeWidth: 5,
                    color: AppColors.primary,
                    backgroundColor: AppColors.track,
                  ),
                ),
                Center(
                  child: Text(
                    '${(share * 100).round()}%',
                    textScaler: TextScaler.noScaling,
                    style: AppText.smallStrong.copyWith(color: AppColors.ink),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroCard extends StatelessWidget {
  const _MacroCard({
    required this.label,
    required this.grams,
    required this.target,
  });

  final String label;
  final int grams;
  final int target;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: AppCard(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(label, style: AppText.small),
            Text('$grams g', style: AppText.fieldValueSmall),
            FittedBox(child: Text('Target $target g', style: AppText.caption)),
            const SizedBox(height: 2),
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: target == 0 ? 0 : (grams / target).clamp(0, 1),
                minHeight: 5,
                borderRadius: BorderRadius.circular(3),
                color: AppColors.primary,
                backgroundColor: AppColors.track,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({
    required this.log,
    required this.selected,
    required this.onSelected,
  });

  final NutritionLog log;
  final int selected;
  final ValueChanged<int> onSelected;

  static const _height = 96.0;

  @override
  Widget build(BuildContext context) {
    final top = [
      log.targetKcal,
      for (final day in log.days) day.kcal,
    ].reduce((a, b) => a > b ? a : b);
    return AppCard(
      selected: true,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'Target ${formatThousands(log.targetKcal)} kcal a day',
            style: AppText.small,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 6,
            children: [
              for (final (i, day) in log.days.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == selected,
                    label: '${weekdayName(day.date.weekday)}, ${day.kcal} kcal',
                    excludeSemantics: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelected(i),
                      child: Column(
                        spacing: 4,
                        children: [
                          FittedBox(
                            child: Text(
                              formatThousands(day.kcal),
                              style: AppText.caption.copyWith(fontSize: 10),
                            ),
                          ),
                          Container(
                            height: _height * day.kcal / top,
                            decoration: BoxDecoration(
                              color: i == selected
                                  ? AppColors.primary
                                  : AppColors.primaryDisabled,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                          FittedBox(
                            child: Text(
                              i == log.days.length - 1
                                  ? 'Latest'
                                  : weekdayShort(day.date.weekday),
                              style: i == selected
                                  ? AppText.smallStrong
                                  : AppText.small,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Text(
            '${log.daysWithinTarget} of ${log.days.length} days within target  '
            '•  Average ${formatThousands(log.averageKcal)} kcal',
            style: AppText.smallStrong,
          ),
        ],
      ),
    );
  }
}
