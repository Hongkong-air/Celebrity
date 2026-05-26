import 'dart:convert';

class JsBridgeService {
  final Function(String) _evaluateJavascript;
  
  JsBridgeService(this._evaluateJavascript);
  
  /// 发送说话指令到数字人
  Future<void> speakText(String text, String ttsPrompt) async {
    final message = {
      'type': 'speak',
      'text': text,
      'ttsPrompt': ttsPrompt,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await _sendMessage(message);
  }
  
  /// 发送情感状态更新
  Future<void> updateEmotion(String emotion) async {
    final message = {
      'type': 'emotion',
      'emotion': emotion,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await _sendMessage(message);
  }
  
  /// 发送动作指令
  Future<void> playAnimation(String animationName) async {
    final message = {
      'type': 'animation',
      'animation': animationName,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await _sendMessage(message);
  }
  
  /// 发送停止指令
  Future<void> stopSpeaking() async {
    final message = {
      'type': 'stop',
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await _sendMessage(message);
  }
  
  /// 发送加载完成通知
  Future<void> notifyReady() async {
    final message = {
      'type': 'ready',
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await _sendMessage(message);
  }
  
  Future<void> _sendMessage(Map<String, dynamic> message) async {
    final jsonString = jsonEncode(message);
    // 转义单引号和双引号以避免JS语法错误
    final escapedJson = jsonString.replaceAll("'", "\\'").replaceAll('"', '\\"');
    await _evaluateJavascript("window.digitalHuman?.handleMessage('$escapedJson');");
  }
}