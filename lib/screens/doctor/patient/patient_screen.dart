import 'package:flutter/material.dart';

import '../../../models/doctor/patient_record.dart';
import '../../../state/app_scope.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../widgets/add_card.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_message.dart';
import '../../../widgets/app_sheet.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/screen_top_bar.dart';
import '../../../widgets/square_icon_button.dart';
import '../../../widgets/step_flow.dart';
import '../../../widgets/tab_chips.dart';
import '../doctor_navigation.dart';
import '../visits/visit_actions.dart';
import '../visits/visit_card.dart';
import '../widgets/person_row.dart';
import 'chart_tab.dart';
import 'overview_sections.dart';
import 'patient_tab.dart';
import 'plan_tab.dart';

class PatientScreen extends StatefulWidget {
  const PatientScreen({
    super.key,
    required this.patientId,
    this.initialTab = PatientTab.overview,
  });

  final int patientId;
  final PatientTab initialTab;

  @override
  State<PatientScreen> createState() => _PatientScreenState();
}

class _PatientScreenState extends State<PatientScreen> {
  late PatientTab _tab = widget.initialTab;

  void _open(PatientTab tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final doctor = services.doctor;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([doctor.patients, doctor.appointments]),
          builder: (context, _) {
            final patient = doctor.patients.byId(widget.patientId);
            if (patient == null) return const ScreenTopBar(title: 'Patient');
            final now = services.now();
            return Column(
              children: [
                ScreenTopBar(
                  title: 'Patient',
                  subtitle: 'Records and treatment',
                  trailing: SquareIconButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    tooltip: 'Chat with ${patient.name}',
                    onPressed: () => openChat(context, patient.id),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: PersonRow(
                      name: patient.name,
                      subtitle: patient.basics(now),
                      onDark: true,
                    ),
                  ),
                ),
                TabChips<PatientTab>(
                  options: PatientTab.values,
                  labelOf: (tab) => tab.label,
                  value: _tab,
                  onChanged: _open,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    key: ValueKey(_tab),
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: switch (_tab) {
                      PatientTab.overview => Column(
                        spacing: 16,
                        children: [
                          SnapshotCard(
                            patient: patient,
                            now: now,
                            onChart: () => _open(PatientTab.chart),
                          ),
                          MedicationsCard(
                            patient: patient,
                            onManage: () => _open(PatientTab.plan),
                          ),
                          LabsCard(patient: patient),
                        ],
                      ),
                      PatientTab.chart => ChartTab(patient: patient),
                      PatientTab.plan => PlanTab(patient: patient),
                      PatientTab.labs => LabsCard(patient: patient),
                      PatientTab.notes => _NotesTab(patient: patient),
                      PatientTab.visits => _VisitsTab(
                        patient: patient,
                        now: now,
                      ),
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NotesTab extends StatelessWidget {
  const _NotesTab({required this.patient});

  final PatientRecord patient;

  Future<void> _add(BuildContext context) async {
    final store = AppScope.of(context).doctor.patients;
    final text = await showAppSheet<String>(
      context,
      eyebrow: patient.name,
      title: 'Add a note',
      builder: (_) => const _NoteSheet(),
    );
    if (text == null) return;
    store.addNote(patient.id, text);
    if (context.mounted) showAppMessage(context, 'Note saved.');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        AddCard(label: 'Add a note', onTap: () => _add(context)),
        for (final note in patient.notes)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(formatDate(note.date), style: AppText.smallStrong),
                Text(note.text, style: AppText.body),
              ],
            ),
          ),
      ],
    );
  }
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet();

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  String _text = '';

  @override
  Widget build(BuildContext context) => FormSheet(
    label: 'Save note',
    issue: _text.trim().isEmpty ? 'Write a note first' : null,
    onSubmit: () => Navigator.of(context).pop(_text.trim()),
    child: AppTextField(
      label: 'Note',
      hint: 'What should be remembered?',
      lines: 6,
      autofocus: true,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      onChanged: (text) => setState(() => _text = text),
    ),
  );
}

class _VisitsTab extends StatelessWidget {
  const _VisitsTab({required this.patient, required this.now});

  final PatientRecord patient;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final visits = AppScope.of(context).doctor.appointments
        .forPatient(patient.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        AddCard(
          label: 'Book a visit',
          onTap: () => bookVisit(context, patientId: patient.id),
        ),
        if (visits.isEmpty)
          const EmptyState(
            icon: Icons.event_available_outlined,
            title: 'No visits yet',
            message: 'Booked and past visits appear here.',
          ),
        for (final visit in visits)
          VisitTile(visit: visit, patient: patient, now: now, showDay: true),
      ],
    );
  }
}
