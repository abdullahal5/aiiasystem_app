import 'package:flutter/material.dart';

import '../../models/body_metrics.dart';
import '../../state/check_in_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/numbers.dart';
import '../../widgets/app_card.dart';
import 'home_actions.dart';

class CheckInSection extends StatelessWidget {
  const CheckInSection({super.key, required this.store, required this.units});

  final CheckInStore store;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final weight = store.weightKg;
    final symptom = store.symptom;
    return Column(
      spacing: 10,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Expanded(
                child: _Tile(
                  icon: Icons.trending_up_rounded,
                  color: AppColors.primary,
                  background: AppColors.mintSurface,
                  label: 'Weight',
                  value: weight == null
                      ? 'Add weight'
                      : '${formatNumber(units.weightFromKg(weight), decimals: 1)} '
                            '${units.weightUnit}',
                  detail: store.weightLoggedToday
                      ? 'Logged today'
                      : 'Tap to log today',
                  onTap: () => logWeight(context),
                ),
              ),
              Expanded(child: _hydration()),
            ],
          ),
        ),
        _Tile(
          icon: Icons.monitor_heart_outlined,
          color: AppColors.purple,
          background: AppColors.purpleSurface,
          label: 'Symptoms',
          value: symptom?.label ?? 'How do you feel?',
          detail: symptom?.detail ?? 'Tap to log today',
          onTap: () => logSymptom(context),
        ),
      ],
    );
  }

  Widget _hydration() {
    const goal = CheckInStore.glassesGoal;
    final glasses = store.glasses;
    return _Tile(
      icon: Icons.water_drop_outlined,
      color: AppColors.blue,
      background: AppColors.infoSurface,
      label: 'Hydration',
      value: '$glasses / $goal glasses',
      detail: glasses >= goal ? 'Goal reached' : 'Tap to add a glass',
      onTap: () => store.setGlasses(glasses + 1),
      trailing: glasses == 0
          ? null
          : IconButton(
              onPressed: () => store.setGlasses(glasses - 1),
              tooltip: 'Remove a glass',
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.remove_circle_outline_rounded,
                size: 20,
                color: AppColors.muted,
              ),
            ),
      footer: Row(
        spacing: 3,
        children: [
          for (var i = 0; i < goal; i++)
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: i < glasses ? AppColors.blue : AppColors.control,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.color,
    required this.background,
    required this.label,
    required this.value,
    required this.detail,
    required this.onTap,
    this.trailing,
    this.footer,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String label;
  final String value;
  final String detail;
  final VoidCallback onTap;
  final Widget? trailing;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          SizedBox(
            height: 36,
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const Spacer(),
                ?trailing,
              ],
            ),
          ),
          Text(label.toUpperCase(), style: AppText.fieldLabelStrong),
          Text(value, style: AppText.cardTitle),
          Text(detail, style: AppText.small.copyWith(color: AppColors.muted)),
          ?footer,
        ],
      ),
    );
  }
}
