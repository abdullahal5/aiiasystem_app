import 'package:flutter/material.dart';

import '../../../models/doctor/health_data.dart';
import '../../../state/app_scope.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../utils/numbers.dart';
import '../../../widgets/app_message.dart';
import '../../../widgets/app_sheet.dart';
import '../../../widgets/panel_card.dart';
import '../../../widgets/step_flow.dart';
import '../widgets/level_pill.dart';

Future<void> showLabSheet(
  BuildContext context,
  int patientId,
  LabReport lab,
) async {
  final store = AppScope.of(context).doctor.patients;
  final name = store.byId(patientId)?.name ?? '';
  final toggled = await showAppSheet<bool>(
    context,
    eyebrow: name,
    title: lab.name,
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
            child: PanelCard(
              title: formatDate(lab.date),
              children: [
                for (final result in lab.results)
                  MergeSemantics(
                    child: Row(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(result.name, style: AppText.itemTitle),
                              Text(
                                'Range ${formatNumber(result.low)}–'
                                '${formatNumber(result.high)} ${result.unit}',
                                style: AppText.small.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatNumber(result.value),
                          style: AppText.fieldValueSmall,
                        ),
                        LevelPill(result.level),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        FlowFooter(
          label: lab.reviewed ? 'Mark as not reviewed' : 'Mark as reviewed',
          onPressed: () => Navigator.of(sheet).pop(true),
        ),
      ],
    ),
  );
  if (toggled != true) return;
  store.setReviewed(patientId, lab.id, !lab.reviewed);
  if (!context.mounted) return;
  showAppMessage(
    context,
    lab.reviewed
        ? '${lab.name} is back in your review list.'
        : '${lab.name} for $name reviewed.',
    onUndo: () => store.setReviewed(patientId, lab.id, lab.reviewed),
  );
}
