import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/message_model.dart';

class ChatProvider extends ChangeNotifier {
  final List<MessageModel> _messages = [
    MessageModel(
      id: '1',
      sender: MessageSender.user,
      messageText: '10kg Chini add kardo',
      timestamp: DateTime.now().subtract(const Duration(minutes: 6)),
      messageType: MessageType.normal,
    ),
    MessageModel(
      id: '2',
      sender: MessageSender.bot,
      messageText:
          'Added: 10kg Sugar\nCurrent Stock: 45kg\nPrice: ₹42/kg',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      messageType: MessageType.success,
    ),
    MessageModel(
      id: '3',
      sender: MessageSender.user,
      messageText: '2kg Chini bechi cash mein',
      timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
      messageType: MessageType.normal,
    ),
    MessageModel(
      id: '4',
      sender: MessageSender.bot,
      messageText:
          'Sale Recorded: ₹84\nMode: Cash\nRemaining Stock: 43kg',
      timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
      messageType: MessageType.success,
    ),
  ];

  List<MessageModel> get messages => List.unmodifiable(_messages);

  void sendUserMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _messages.add(
      MessageModel(
        id: _id(),
        sender: MessageSender.user,
        messageText: trimmed,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();

    _mockBotReply(trimmed);
  }

  Future<void> _mockBotReply(String userText) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));

    String reply;
    MessageType type = MessageType.normal;

    final lower = userText.toLowerCase();
    if (lower.contains('chini') && lower.contains('add')) {
      reply = 'Added: 10kg Sugar\nCurrent Stock: 55kg\nPrice: ₹42/kg';
      type = MessageType.success;
    } else if (lower.contains('bechi') || lower.contains('sold')) {
      reply = 'Sale Recorded: ₹84\nMode: Cash\nRemaining Stock: 53kg';
      type = MessageType.success;
    } else {
      reply = 'Noted. I have saved this business update. ✅';
      type = MessageType.system;
    }

    _messages.add(
      MessageModel(
        id: _id(),
        sender: MessageSender.bot,
        messageText: reply,
        timestamp: DateTime.now(),
        messageType: type,
      ),
    );
    notifyListeners();
  }

  String _id() => DateTime.now().microsecondsSinceEpoch.toString();
}
