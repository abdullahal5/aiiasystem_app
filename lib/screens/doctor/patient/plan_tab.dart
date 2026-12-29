import 'package:flutter/material.dart';

import '../../../models/doctor/patient_record.dart';
import '../../../models/doctor/prescription.dart';
import '../../../state/app_scope.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../widgets/add_card.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_sheet.dart';
import '../../../widgets/app_message.dart';
import '../../../widgets/confirm_dialog.dart';
import '../../../widgets/panel_card.dart';
import '../../../widgets/segmented_toggle.dart';
import '../../../widgets/status_pill.dart';
import 'prescribing/change_dose_sheet.dart';
import 'prescribing/prescribe_medicine_sheet.dart';
import 'prescribing/prescribe_protocol_sheet.dart';

enum _View {
  protocol('Protocol'),
  medication('Medication');

  const _View(this.label);

  final String label;
}

class PlanTab extends StatefulWidget {
  const PlanTab({super.key, required this.patient});

  final PatientRecord patient;

  @override
  State<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends State<PlanTab> {
  _View _view = _View.medication;

  Future<void> _addProtocol() async {
    final store = AppScope.of(context).doctor.patients;
    final result = await showAppSheet<ProtocolPrescription>(
      context,
      eyebrow: widget.patient.name,
      title: 'Prescribe Protocol',
      builder: (_) => PrescribeProtocolSheet(patient: widget.patient),
    );
    if (result == null) return;
    store
      ..addPlan(widget.patient.id, result.plan.build())
      ..prescribe(widget.patient.id, result.medicine);
    if (mounted) showAppMessage(context, '${result.plan.title} prescribed.');
  }

  Future<void> _addMedicine() async {
    final store = AppScope.of(context).doctor.patients;
    final draft = await showAppSheet<PrescriptionDraft>(
      context,
      eyebrow: widget.patient.name,
      title: 'Add Medication',
      builder: (_) => PrescribeMedicineSheet(patient: widget.patient),
    );
    if (draft == null) return;
    final added = store.prescribe(widget.patient.id, draft);
    if (mounted) showAppMessage(context, '${added.medicine.name} prescribed.');
  }

  @override
  Widget build(BuildContext context) {
    final patient = widget.patient;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        SegmentedToggle<_View>(
          options: _View.values,
          labelOf: (view) => view.label,
          value: _view,
          onChanged: (view) => setState(() => _view = view),
        ),
        if (_view == _View.protocol) ...[
          for (final plan in patient.plans) _PlanCard(plan),
          AddCard(label: 'Add protocol', onTap: _addProtocol),
        ] else ...[
          for (final item in patient.active)
            _MedicineCard(patientId: patient.id, item: item),
          AddCard(label: 'Add medication', onTap: _addMedicine),
          if (patient.stopped.isNotEmpty)
            PanelCard(
              title: 'Discontinued',
              children: [
                for (final item in patient.stopped)
                  ValueRow(
                    label: 'Stopped ${formatMonthDay(item.stoppedOn!)}',
                    value: '${item.medicine.name} ${item.dose.label}',
                  ),
              ],
            ),
        ],
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard(this.plan);

  final CarePlan plan;

  @override
  Widget build(BuildContext context) => PanelCard(
    title: plan.title,
    children: [
      ValueRow(label: 'Protocol', value: plan.protocol),
      ValueRow(label: 'Clinical goal', value: plan.goal),
      ValueRow(
        label: 'Dates',
        value: '${formatMonthDay(plan.start)} – ${formatMonthDay(plan.end)}',
      ),
    ],
  );
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({required this.patientId, required this.item});

  final int patientId;
  final Prescription item;

  Future<void> _change(BuildContext context) async {
    final store = AppScope.of(context).doctor.patients;
    final amount = await showAppSheet<double>(
      context,
      eyebrow: item.medicine.name,
      title: 'Modify dose',
      builder: (_) => ChangeDoseSheet(prescription: item),
    );
    if (amount == null) return;
    store.changeDose(patientId, item, amount);
    if (!context.mounted) return;
    showAppMessage(
      context,
      '${item.medicine.name} dose updated.',
      onUndo: () => store.replace(patientId, item),
    );
  }

  Future<void> _stop(BuildContext context) async {
    final store = AppScope.of(context).doctor.patients;
    final name = item.medicine.name;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Discontinue $name?',
      message: 'It moves to discontinued medications and cannot be refilled.',
      confirmLabel: 'Discontinue',
      destructive: true,
    );
    if (!confirmed) return;
    store.discontinue(patientId, item);
    if (!context.mounted) return;
    showAppMessage(
      context,
      '$name discontinued.',
      tone: MessageTone.info,
      onUndo: () => store.replace(patientId, item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final refills = item.refills;
    return AppCard(
      radius: 20,
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.medicine.group case final group?)
                      Text(group.toUpperCase(), style: AppText.eyebrow),
                    Text(item.medicine.name, style: AppText.fieldValue),
                  ],
                ),
              ),
              Text(item.dose.label, style: AppText.link.copyWith(fontSize: 16)),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill(
                label: item.frequency.label,
                icon: Icons.schedule_rounded,
              ),
              StatusPill(label: item.route.label),
              StatusPill(
                label: refills == 0
                    ? 'No refills left'
                    : '$refills ${refills == 1 ? 'refill' : 'refills'}',
                color: refills == 0 ? AppColors.warning : AppColors.primary,
                background: refills == 0
                    ? AppColors.warningSurface
                    : AppColors.mintSurface,
              ),
            ],
          ),
          Text(item.instructions, style: AppText.body),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: AppButton(
                  label: 'Modify dose',
                  showArrow: false,
                  height: 44,
                  onPressed: () => _change(context),
                ),
              ),
              Expanded(
                child: AppButton(
                  label: 'Discontinue',
                  outlined: true,
                  showArrow: false,
                  height: 44,
                  color: AppColors.danger,
                  onPressed: () => _stop(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
