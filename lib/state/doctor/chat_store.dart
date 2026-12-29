import 'package:flutter/foundation.dart';

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.time,
    required this.fromDoctor,
  });

  final String text;
  final DateTime time;
  final bool fromDoctor;
}

/// Conversations by patient. Messages stay on the device in this version.
class ChatStore extends ChangeNotifier {
  ChatStore({required this.now});

  final DateTime Function() now;
  final _threads = <int, List<ChatMessage>>{};
  final _unread = <int>{};

  List<ChatMessage> thread(int patientId) =>
      List.unmodifiable(_threads[patientId] ?? const []);
  bool isUnread(int patientId) => _unread.contains(patientId);
  bool get hasUnread => _unread.isNotEmpty;

  /// Patients with messages, latest first.
  List<int> get patientIds => _threads.keys.toList()
    ..sort((a, b) => _threads[b]!.last.time.compareTo(_threads[a]!.last.time));

  void send(int patientId, String text) =>
      _add(patientId, ChatMessage(text: text, time: now(), fromDoctor: true));

  void receive(int patientId, String text, DateTime time) {
    _unread.add(patientId);
    _add(patientId, ChatMessage(text: text, time: time, fromDoctor: false));
  }

  void markRead(int patientId) {
    if (_unread.remove(patientId)) notifyListeners();
  }

  void clear() {
    _threads.clear();
    _unread.clear();
    notifyListeners();
  }

  void _add(int patientId, ChatMessage message) {
    _threads.putIfAbsent(patientId, () => []).add(message);
    notifyListeners();
  }
}
