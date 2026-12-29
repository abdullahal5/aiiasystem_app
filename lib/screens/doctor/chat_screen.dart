import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../../state/doctor/chat_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/dates.dart';
import '../../widgets/screen_top_bar.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.patientId});

  final int patientId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final _doctor = AppScope.of(context).doctor;
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    // After this frame, because the screens below are listening.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _doctor.chats.markRead(widget.patientId);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    _doctor.chats.send(widget.patientId, text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final name = _doctor.patients.byId(widget.patientId)?.name ?? '';
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(title: name, subtitle: 'Patient'),
            Expanded(
              child: ListenableBuilder(
                listenable: _doctor.chats,
                builder: (context, _) {
                  final messages = _doctor.chats.thread(widget.patientId);
                  if (messages.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          'Say hello to $name.',
                          textAlign: TextAlign.center,
                          style: AppText.body,
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    // Starts at the newest message.
                    reverse: true,
                    padding: const EdgeInsets.all(24),
                    itemCount: messages.length,
                    itemBuilder: (_, index) =>
                        _Bubble(messages[messages.length - 1 - index]),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 10,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _send(),
                      style: AppText.fieldInput,
                      cursorColor: AppColors.primary,
                      decoration: InputDecoration(
                        hintText: 'Write a message',
                        hintStyle: AppText.fieldInput.copyWith(
                          color: AppColors.muted,
                        ),
                        filled: true,
                        fillColor: AppColors.surface,
                        isDense: true,
                        contentPadding: const EdgeInsets.all(15),
                        enabledBorder: _border(AppColors.border),
                        focusedBorder: _border(AppColors.primary),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _send,
                    tooltip: 'Send',
                    icon: const Icon(
                      Icons.arrow_upward_rounded,
                      color: AppColors.surface,
                    ),
                    style: IconButton.styleFrom(
                      fixedSize: const Size.square(48),
                      backgroundColor: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.message);

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final mine = message.fromDoctor;
    const round = Radius.circular(18);
    const tight = Radius.circular(5);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.74,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : AppColors.surface,
          border: mine ? null : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.only(
            topLeft: round,
            topRight: round,
            bottomLeft: mine ? round : tight,
            bottomRight: mine ? tight : round,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 2,
          children: [
            Text(
              message.text,
              style: AppText.body.copyWith(
                color: mine ? AppColors.surface : AppColors.ink,
              ),
            ),
            Text(
              formatTime(message.time.hour, message.time.minute),
              style: AppText.caption.copyWith(
                fontSize: 10,
                color: mine ? AppColors.mint : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
