import 'package:flutter/material.dart';

import '../../models/doctor/patient_record.dart';
import '../../state/app_scope.dart';
import '../../state/doctor/patient_store.dart';
import '../../theme/app_text.dart';
import '../../utils/dates.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_message.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/screen_top_bar.dart';
import '../../widgets/segmented_toggle.dart';
import 'patient/lab_sheet.dart';
import 'widgets/person_row.dart';

enum ReviewKind { labs, refills }

/// Everything that waits for the doctor's answer.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.initial});

  final ReviewKind initial;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late ReviewKind _kind = widget.initial;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final store = services.doctor.patients;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final labs = store.labsToReview;
            final refills = store.refills;
            final now = services.now();
            return Column(
              children: [
                const ScreenTopBar(title: 'Needs your attention'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: SegmentedToggle<ReviewKind>(
                    options: ReviewKind.values,
                    labelOf: (kind) => switch (kind) {
                      ReviewKind.labs => 'Labs (${labs.length})',
                      ReviewKind.refills => 'Refills (${refills.length})',
                    },
                    value: _kind,
                    onChanged: (kind) => setState(() => _kind = kind),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    children: switch (_kind) {
                      ReviewKind.labs => [
                        if (labs.isEmpty)
                          const EmptyState(
                            icon: Icons.task_alt_rounded,
                            title: 'All caught up',
                            message: 'New lab results appear here.',
                          ),
                        for (final (patient, lab) in labs)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: AppCard(
                              padding: const EdgeInsets.all(14),
                              onTap: () =>
                                  showLabSheet(context, patient.id, lab),
                              child: PersonRow(
                                name: patient.name,
                                subtitle:
                                    '${lab.name}  •  '
                                    '${formatMonthDay(lab.date)}  •  '
                                    '${lab.outOfRange} out of range',
                                trailing: rowChevron,
                              ),
                            ),
                          ),
                      ],
                      ReviewKind.refills => [
                        if (refills.isEmpty)
                          const EmptyState(
                            icon: Icons.task_alt_rounded,
                            title: 'All caught up',
                            message: 'New refill requests appear here.',
                          ),
                        for (final request in refills)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _RefillCard(
                              request: request,
                              store: store,
                              now: now,
                            ),
                          ),
                      ],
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

class _RefillCard extends StatelessWidget {
  const _RefillCard({
    required this.request,
    required this.store,
    required this.now,
  });

  final RefillRequest request;
  final PatientStore store;
  final DateTime now;

  void _answer(BuildContext context, {required bool approve}) {
    final name = store.prescriptionOf(request)!.medicine.name;
    final undo = store.answerRefill(request, approve: approve);
    showAppMessage(
      context,
      approve ? '$name refill approved.' : '$name refill declined.',
      tone: approve ? MessageTone.success : MessageTone.info,
      onUndo: undo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = store.prescriptionOf(request)!;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          PersonRow(
            name: store.byId(request.patientId)!.name,
            subtitle: 'Requested: ${formatAgo(request.requested, now)}',
          ),
          Text(
            '${item.medicine.name} ${item.dose.label}, '
            '${item.frequency.label.toLowerCase()}. '
            '${item.refills} refills left. Approving adds '
            '${PatientStore.approvedRefills}.',
            style: AppText.body,
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: AppButton(
                  label: 'Approve',
                  showArrow: false,
                  height: 44,
                  onPressed: () => _answer(context, approve: true),
                ),
              ),
              Expanded(
                child: AppButton(
                  label: 'Decline',
                  outlined: true,
                  showArrow: false,
                  height: 44,
                  onPressed: () => _answer(context, approve: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
