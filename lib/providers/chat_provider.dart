import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:marhababik360/models/message_model.dart';

class ChatProvider with ChangeNotifier {
  Map<String, List<MessageModel>> _conversations = {};
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  ChatProvider() {
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final conversationsJson = prefs.getString('conversations');
      if (conversationsJson != null) {
        final Map<String, dynamic> decoded = jsonDecode(conversationsJson);
        _conversations = decoded.map((key, value) {
          final List<dynamic> messages = value;
          return MapEntry(key, messages.map((m) => MessageModel.fromJson(m)).toList());
        });
      } else {
        _conversations = _getMockConversations();
        await _saveConversations();
      }
    } catch (e) {
      debugPrint('Error loading conversations: $e');
      _conversations = _getMockConversations();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveConversations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final conversationsJson = jsonEncode(
          _conversations.map((key, value) => MapEntry(key, value.map((m) => m.toJson()).toList()))
      );
      await prefs.setString('conversations', conversationsJson);
    } catch (e) {
      debugPrint('Error saving conversations: $e');
    }
  }

  Map<String, List<MessageModel>> _getMockConversations() => {
    '1_2': [
      MessageModel(
        id: '1',
        senderId: '2',
        receiverId: '1',
        text: 'Hello! How can I help you today?',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      MessageModel(
        id: '2',
        senderId: '1',
        receiverId: '2',
        text: 'Hi! I\'m interested in your services.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
      ),
      MessageModel(
        id: '3',
        senderId: '2',
        receiverId: '1',
        text: 'Great! What service are you looking for?',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
    ],
  };

  String _getConversationKey(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  List<MessageModel> getConversation(String userId1, String userId2) {
    final key = _getConversationKey(userId1, userId2);
    return _conversations[key] ?? [];
  }

  Future<bool> sendMessage({
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    try {
      final key = _getConversationKey(senderId, receiverId);
      final message = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        senderId: senderId,
        receiverId: receiverId,
        text: text,
        timestamp: DateTime.now(),
      );

      if (_conversations[key] == null) {
        _conversations[key] = [];
      }
      _conversations[key]!.add(message);
      await _saveConversations();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error sending message: $e');
      return false;
    }
  }

  List<String> getUserConversations(String userId) {
    final conversations = <String>[];
    _conversations.forEach((key, messages) {
      if (key.contains(userId) && messages.isNotEmpty) {
        final otherUserId = key.split('_').firstWhere((id) => id != userId);
        conversations.add(otherUserId);
      }
    });
    return conversations;
  }
}
