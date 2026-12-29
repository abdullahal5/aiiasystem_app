import 'package:flutter/material.dart';

import '../../../state/app_scope.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/panel_card.dart';
import '../../../widgets/segmented_toggle.dart';
import '../visits/visit_actions.dart';
import '../visits/visit_card.dart';

enum _View {
  upcoming('Upcoming'),
  past('Past');

  const _View(this.label);

  final String label;
}

class AppointmentsTab extends StatefulWidget {
  const AppointmentsTab({super.key, required this.services});

  final AppServices services;

  @override
  State<AppointmentsTab> createState() => _AppointmentsTabState();
}

class _AppointmentsTabState extends State<AppointmentsTab> {
  _View _view = _View.upcoming;

  @override
  Widget build(BuildContext context) {
    final doctor = widget.services.doctor;
    final now = widget.services.now();
    final visits = _view == _View.upcoming
        ? doctor.appointments.upcoming
        : doctor.appointments.past;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        Text('Appointments', style: AppText.headline),
        const SizedBox(height: 16),
        SegmentedToggle<_View>(
          options: _View.values,
          labelOf: (view) => view.label,
          value: _view,
          onChanged: (view) => setState(() => _view = view),
        ),
        const SizedBox(height: 16),
        if (visits.isEmpty)
          EmptyState(
            icon: Icons.calendar_month_outlined,
            title: 'No ${_view.label.toLowerCase()} visits',
            message: _view == _View.upcoming
                ? 'Book a visit to see it here.'
                : 'Completed and cancelled visits appear here.',
          ),
        for (final (i, visit) in visits.indexed) ...[
          if (i == 0 || !isSameDay(visits[i - 1].start, visit.start))
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 12, bottom: 10),
              child: SectionLabel(formatRelativeDay(visit.start, now)),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: VisitTile(
              visit: visit,
              patient: doctor.patients.byId(visit.patientId)!,
              now: now,
            ),
          ),
        ],
        const SizedBox(height: 8),
        AppButton(
          label: 'Book a visit',
          icon: Icons.add_rounded,
          showArrow: false,
          onPressed: () => bookVisit(context),
        ),
      ],
    );
  }
}
