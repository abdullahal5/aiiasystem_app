import 'package:flutter/material.dart';

import '../../../models/doctor/patient_record.dart';
import '../../../state/app_scope.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../utils/dates.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_message.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/option_sheet.dart';
import '../doctor_navigation.dart';
import '../widgets/person_row.dart';

class ChatTab extends StatelessWidget {
  const ChatTab({super.key, required this.services});

  final AppServices services;

  Future<void> _new(BuildContext context) async {
    final patients = services.doctor.patients.all;
    if (patients.isEmpty) {
      showAppMessage(
        context,
        'You can start a chat once you have a patient.',
        tone: MessageTone.info,
      );
      return;
    }
    final patient = await showOptionSheet<PatientRecord>(
      context,
      title: 'Message a patient',
      options: patients,
      labelOf: (patient) => patient.name,
    );
    if (patient != null && context.mounted) openChat(context, patient.id);
  }

  @override
  Widget build(BuildContext context) {
    final chats = services.doctor.chats;
    final now = services.now();
    final ids = chats.patientIds;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        Text('Messages', style: AppText.headline),
        const SizedBox(height: 16),
        if (ids.isEmpty)
          const EmptyState(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'No messages yet',
            message: 'Conversations with your patients appear here.',
          ),
        for (final id in ids)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              onTap: () => openChat(context, id),
              child: PersonRow(
                name: services.doctor.patients.byId(id)?.name ?? '',
                subtitle: chats.thread(id).last.text,
                strong: chats.isUnread(id),
                trailing: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 6,
                    children: [
                      Text(
                        formatAgo(chats.thread(id).last.time, now),
                        style: AppText.caption,
                      ),
                      if (chats.isUnread(id))
                        Semantics(
                          label: 'Unread',
                          child: const CircleAvatar(
                            radius: 4,
                            backgroundColor: AppColors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        AppButton(
          label: 'New message',
          icon: Icons.edit_outlined,
          showArrow: false,
          outlined: true,
          onPressed: () => _new(context),
        ),
      ],
    );
  }
}
