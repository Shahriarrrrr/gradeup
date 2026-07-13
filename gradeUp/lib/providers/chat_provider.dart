import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../services/api_service.dart';

class ChatProvider extends ChangeNotifier {
  final ApiService _api;

  ChatProvider({ApiService? api}) : _api = api ?? ApiService() {
    loadMessages();
  }

  List<ChatMessage> _messages = [];
  bool _isLoading = false;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;

  /// Loads chat history from the backend (the welcome message lives there too).
  Future<void> loadMessages() async {
    _isLoading = true;
    notifyListeners();
    try {
      _messages = await _api.getChatMessages();
    } catch (e) {
      debugPrint('ChatProvider.loadMessages failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadMessages();

  /// Appends the user's message immediately, then appends the AI reply from the
  /// backend. Falls back to a local rule-based reply if the request fails.
  Future<void> sendMessage(String text) async {
    _messages.add(ChatMessage(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    ));
    notifyListeners();

    try {
      final reply = await _api.sendChatMessage(text);
      _messages.add(reply);
    } catch (e) {
      debugPrint('ChatProvider.sendMessage failed, using local reply: $e');
      _messages.add(ChatMessage(
        text: _generateResponse(text),
        isUser: false,
        timestamp: DateTime.now(),
      ));
    }
    notifyListeners();
  }

  // Local fallback mirroring the backend's rule-based assistant.
  String _generateResponse(String userMessage) {
    final lowerCase = userMessage.toLowerCase();

    if (lowerCase.contains('gpa')) {
      return 'I can\'t reach the server right now, so I can\'t look up your latest GPA. Once you\'re back online, ask me again and I\'ll pull it from your profile.';
    } else if (lowerCase.contains('assignment') || lowerCase.contains('homework')) {
      return 'I\'m offline at the moment, so I can\'t read your assignment list. Check the Home tab for the deadlines that were loaded earlier.';
    } else if (lowerCase.contains('study') || lowerCase.contains('tips')) {
      return 'Here are some effective study tips:\n• Use the Pomodoro Technique (25 min focus, 5 min break)\n• Create summary notes after each lecture\n• Form study groups with classmates\n• Practice active recall instead of just re-reading';
    } else if (lowerCase.contains('stress') || lowerCase.contains('anxiety')) {
      return 'It\'s normal to feel stressed during academic studies. Try:\n• Regular exercise and proper sleep\n• Breaking large tasks into smaller ones\n• Taking regular breaks\n• Talking to friends, family, or counselors\n• Using relaxation techniques like deep breathing';
    } else {
      return 'I\'m having trouble reaching the server, so I\'m answering offline. You can still ask me about:\n• Study strategies\n• Stress management\n• Assignment planning';
    }
  }
}
