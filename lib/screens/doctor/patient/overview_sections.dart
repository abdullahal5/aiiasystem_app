import 'package:flutter/material.dart';

import '../../../models/doctor/health_data.dart';
import '../../../models/doctor/patient_record.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../widgets/compact_button.dart';
import '../../../widgets/panel_card.dart';
import '../widgets/person_row.dart';
import 'lab_sheet.dart';

class SnapshotCard extends StatelessWidget {
  const SnapshotCard({
    super.key,
    required this.patient,
    required this.now,
    required this.onChart,
  });

  final PatientRecord patient;
  final DateTime now;
  final VoidCallback onChart;

  static String _list(List<String> items) =>
      items.isEmpty ? 'None known' : items.join(', ');

  @override
  Widget build(BuildContext context) {
    return PanelCard(
      title: 'Patient snapshot',
      trailing: CompactButton(
        label: 'Chart',
        outlined: true,
        onPressed: onChart,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            PersonRow(name: patient.name, subtitle: patient.basics(now)),
            Text(patient.message, style: AppText.body),
          ],
        ),
        ValueRow(label: 'Conditions', value: _list(patient.conditions)),
        ValueRow(label: 'Allergies', value: _list(patient.allergies)),
      ],
    );
  }
}

class MedicationsCard extends StatelessWidget {
  const MedicationsCard({
    super.key,
    required this.patient,
    required this.onManage,
  });

  final PatientRecord patient;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final active = patient.active;
    return PanelCard(
      title: 'Current medications (${active.length})',
      trailing: CompactButton(
        label: 'Manage',
        outlined: true,
        onPressed: onManage,
      ),
      children: [
        if (active.isEmpty) Text('No active medications.', style: AppText.body),
        for (final item in active)
          MergeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.medicine.name, style: AppText.itemTitle),
                      Text(item.dose.label, style: AppText.smallStrong),
                    ],
                  ),
                ),
                Text(
                  item.frequency.label,
                  style: AppText.small.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class LabsCard extends StatelessWidget {
  const LabsCard({super.key, required this.patient});

  final PatientRecord patient;

  @override
  Widget build(BuildContext context) {
    return PanelCard(
      title: 'Recent labs (${patient.labs.length})',
      children: [
        if (patient.labs.isEmpty) Text('No results yet.', style: AppText.body),
        for (final lab in patient.labs) LabRow(patientId: patient.id, lab: lab),
      ],
    );
  }
}

class LabRow extends StatelessWidget {
  const LabRow({super.key, required this.patientId, required this.lab});

  final int patientId;
  final LabReport lab;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lab.name, style: AppText.itemTitle),
              Text(
                '${formatMonthDay(lab.date)}, ${lab.date.year}  •  '
                '${lab.reviewed ? 'Reviewed' : 'To review'}',
                style: AppText.small.copyWith(
                  color: lab.reviewed ? AppColors.muted : AppColors.warning,
                ),
              ),
            ],
          ),
        ),
        CompactButton(
          label: 'View',
          semanticLabel: 'View ${lab.name}',
          outlined: true,
          onPressed: () => showLabSheet(context, patientId, lab),
        ),
      ],
    );
  }
}
