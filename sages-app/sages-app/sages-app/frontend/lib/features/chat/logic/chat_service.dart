import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sages_app/config.dart';
import 'package:sages_app/features/digital_human/logic/digital_human_controller.dart';

class ChatService {
  final DigitalHumanController _digitalHumanController;
  final Function(String, String) _onNewMessage; // 回调：文本内容, tts_prompt
  
  ChatService(this._digitalHumanController, this._onNewMessage);
  
  Future<void> sendMessage(String message, String characterName) async {
    try {
      // 设置思考状态
      _digitalHumanController.startThinking();
      
      final response = await http.post(
        Uri.parse('${AppConfig.apiUrl}/v1/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': message,
          'character_name': characterName,
        }),
      );
      
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final answerText = responseData['answer_text'] as String;
        final ttsPrompt = responseData['tts_prompt'] as String;
        
        // 解析tts_prompt并更新情感状态
        _digitalHumanController.parseTtsPrompt(ttsPrompt);
        
        // 通知UI显示新消息并触发动画
        _onNewMessage(answerText, ttsPrompt);
        
        // 切换到说话状态
        _digitalHumanController.startSpeaking();
      } else {
        throw Exception('API request failed with status ${response.statusCode}');
      }
    } catch (e) {
      print('Error sending message: $e');
      _digitalHumanController.setError();
      // 可以在这里显示错误消息
    } finally {
      // 确保最终回到闲置状态（实际应该在语音播放完成后）
      // 这里简化处理，实际项目中应该监听语音播放完成事件
      Future.delayed(const Duration(seconds: 3), () {
        if (_digitalHumanController.status != DigitalHumanController().status) {
          _digitalHumanController.setIdle();
        }
      });
    }
  }
}