import 'package:flutter/material.dart';

import '../../models/dose.dart';
import '../../models/dose_plan.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_card.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/number_badge.dart';
import '../../widgets/number_field.dart';
import '../../widgets/segmented_toggle.dart';

class DoseStepForm extends StatelessWidget {
  const DoseStepForm({super.key, required this.plan, required this.onChanged});

  final DosePlan plan;
  final ValueChanged<DosePlan> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        LabeledField(
          label: 'Current dose',
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                flex: 4,
                child: NumberField(
                  semanticLabel: 'Current dose',
                  value: plan.currentAmount,
                  onChanged: (value) => onChanged(plan.withAmount(0, value)),
                ),
              ),
              Expanded(
                flex: 6,
                child: SegmentedToggle<DoseUnit>(
                  options: DoseUnit.values,
                  labelOf: (unit) => unit.label,
                  value: plan.unit,
                  onChanged: (unit) => onChanged(plan.withUnit(unit)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Expanded(child: GroupTitle('Dose steps (optional)')),
            TextButton.icon(
              onPressed: () => onChanged(plan.addStep()),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text('Add dose step', style: AppText.smallStrong),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ],
        ),
        if (!plan.hasTitration)
          Text(
            'Add a step if your clinician planned a change in dose. Otherwise '
            'your dose stays the same.',
            style: AppText.small.copyWith(color: AppColors.muted),
          )
        else ...[
          for (var i = 0; i < plan.steps.length; i++)
            _StepRow(index: i, plan: plan, onChanged: onChanged),
          if (plan.issue == null) ...[
            const SizedBox(height: 4),
            _Timeline(plan: plan),
            Text(
              'Step 1 is your current dose. The last dose continues after its '
              'weeks end.',
              style: AppText.small.copyWith(color: AppColors.muted),
            ),
          ],
        ],
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.index,
    required this.plan,
    required this.onChanged,
  });

  final int index;
  final DosePlan plan;
  final ValueChanged<DosePlan> onChanged;

  @override
  Widget build(BuildContext context) {
    final step = plan.steps[index];
    final number = index + 1;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(10, 8, 0, 8),
      child: Row(
        spacing: 7,
        children: [
          NumberBadge(number),
          Expanded(
            flex: 3,
            child: NumberField(
              semanticLabel: 'Step $number dose',
              compact: true,
              value: step.amount,
              onChanged: (value) => onChanged(plan.withAmount(index, value)),
            ),
          ),
          _unit(plan.unit.label),
          Expanded(
            flex: 2,
            child: NumberField(
              semanticLabel: 'Step $number weeks',
              compact: true,
              value: step.weeks?.toDouble(),
              onChanged: (value) =>
                  onChanged(plan.withWeeks(index, value?.floor())),
            ),
          ),
          _unit('weeks'),
          IconButton(
            onPressed: () => onChanged(plan.removeStep(index)),
            tooltip: 'Remove step $number',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }

  Widget _unit(String text) => Flexible(
    flex: 2,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, style: AppText.small),
    ),
  );
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.plan});

  final DosePlan plan;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (i, step) in plan.steps.indexed)
            SizedBox(
              width: 104,
              child: Column(
                spacing: 4,
                children: [
                  SizedBox(
                    height: 20,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Divider(color: AppColors.track, thickness: 2),
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary,
                            border: Border.all(color: AppColors.mint, width: 4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    Dose(step.amount!, plan.unit).label,
                    style: AppText.smallStrong.copyWith(color: AppColors.ink),
                  ),
                  Text(_weeks(i), style: AppText.small),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _weeks(int index) {
    final (from, to) = plan.weeksOf(index);
    return from == to ? 'Wk $from' : 'Wk $from–$to';
  }
}
