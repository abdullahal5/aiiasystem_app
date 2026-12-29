import 'package:flutter/material.dart';

import '../../models/tracking_goal.dart';
import '../../widgets/choice_card.dart';

class GoalStep extends StatelessWidget {
  const GoalStep({super.key, required this.goal, required this.onChanged});

  final TrackingGoal? goal;
  final ValueChanged<TrackingGoal> onChanged;

  static IconData _iconOf(TrackingGoal goal) => switch (goal) {
    TrackingGoal.glp1 => Icons.water_drop_outlined,
    TrackingGoal.peptide => Icons.medication_outlined,
    TrackingGoal.both => Icons.monitor_heart_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        for (final option in TrackingGoal.values)
          ChoiceCard(
            icon: _iconOf(option),
            title: option.title,
            description: option.description,
            selected: option == goal,
            onTap: () => onChanged(option),
          ),
      ],
    );
  }
}
