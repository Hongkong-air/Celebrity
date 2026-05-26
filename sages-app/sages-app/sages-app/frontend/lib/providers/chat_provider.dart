import 'package:flutter/foundation.dart';
import '../models/message.dart';
import '../services/api_service.dart';

class ChatProvider with ChangeNotifier {
  final List<Message> _messages = [];
  bool _isLoading = false;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;

  void addMessage(Message message) {
    _messages.add(message);
    notifyListeners();
  }

  void clearMessages() {
    _messages.clear();
    notifyListeners();
  }

  Future<void> sendMessage(String characterId, String content) async {
    if (content.trim().isEmpty) return;

    // 添加用户消息
    final userMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      type: MessageType.user,
      timestamp: DateTime.now(),
    );
    addMessage(userMessage);

    _isLoading = true;
    notifyListeners();

    try {
      // 获取AI回复
      final aiMessage = await ApiService().sendMessage(characterId, content);
      addMessage(aiMessage);
    } catch (e) {
      if (kDebugMode) {
        print('Error sending message: $e');
      }
      // 添加错误消息
      final errorMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: '抱歉，暂时无法获取回复，请稍后再试。',
        type: MessageType.character,
        timestamp: DateTime.now(),
        characterId: characterId,
      );
      addMessage(errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}