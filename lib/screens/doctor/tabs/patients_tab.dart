import 'package:flutter/material.dart';

import '../../../state/app_scope.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/search_input.dart';
import '../doctor_navigation.dart';
import '../widgets/person_row.dart';

class PatientsTab extends StatefulWidget {
  const PatientsTab({super.key, required this.services});

  final AppServices services;

  @override
  State<PatientsTab> createState() => _PatientsTabState();
}

class _PatientsTabState extends State<PatientsTab> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.services.doctor.patients;
    final found = store.search(_query.text);
    final now = widget.services.now();
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        Text('Patients', style: AppText.headline),
        const SizedBox(height: 16),
        AppCard(
          padding: EdgeInsets.zero,
          child: SearchInput(
            controller: _query,
            hint: 'Search by name or condition',
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 14),
        if (found.isEmpty)
          EmptyState(
            icon: Icons.people_outline_rounded,
            title: store.all.isEmpty ? 'No patients yet' : 'No matches',
            message: store.all.isEmpty
                ? 'Patients appear here once they are assigned to you.'
                : 'Try another name or condition.',
          ),
        for (final patient in found)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              onTap: () => openPatient(context, patient.id),
              child: PersonRow(
                name: patient.name,
                subtitle: patient.summary(now),
                trailing: rowChevron,
              ),
            ),
          ),
      ],
    );
  }
}
