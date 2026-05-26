import 'package:flutter/material.dart';
import 'package:sages_app/core/constants/digital_human_config.dart';

class DigitalHumanController extends ChangeNotifier {
  String _status = DigitalHumanConfig.statusIdle;
  String _emotion = DigitalHumanConfig.emotionNeutral;
  String _currentAnimation = DigitalHumanConfig.animationIdle;
  
  String get status => _status;
  String get emotion => _emotion;
  String get currentAnimation => _currentAnimation;
  
  void setStatus(String newStatus) {
    if (_status != newStatus) {
      _status = newStatus;
      notifyListeners();
    }
  }
  
  void setEmotion(String newEmotion) {
    if (_emotion != newEmotion) {
      _emotion = newEmotion;
      notifyListeners();
    }
  }
  
  void setCurrentAnimation(String animation) {
    if (_currentAnimation != animation) {
      _currentAnimation = animation;
      notifyListeners();
    }
  }
  
  void startSpeaking() {
    setStatus(DigitalHumanConfig.statusSpeaking);
    setCurrentAnimation(DigitalHumanConfig.animationSpeak);
  }
  
  void startThinking() {
    setStatus(DigitalHumanConfig.statusThinking);
    setCurrentAnimation(DigitalHumanConfig.animationThink);
  }
  
  void setIdle() {
    setStatus(DigitalHumanConfig.statusIdle);
    setCurrentAnimation(DigitalHumanConfig.animationIdle);
  }
  
  void setLoading() {
    setStatus(DigitalHumanConfig.statusLoading);
  }
  
  void setError() {
    setStatus(DigitalHumanConfig.statusError);
  }
  
  // 根据tts_prompt解析情感和语音参数
  void parseTtsPrompt(String ttsPrompt) {
    if (ttsPrompt.isEmpty) return;
    
    // 解析格式: [角色语气]|情感类型|语速等参数
    final parts = ttsPrompt.split('|');
    if (parts.length >= 2) {
      final emotionPart = parts[1].trim();
      setEmotion(_mapEmotion(emotionPart));
    }
  }
  
  String _mapEmotion(String emotionText) {
    // 将中文情感描述映射到内部常量
    switch (emotionText) {
      case '感慨':
        return DigitalHumanConfig.emotionThoughtful;
      case '严肃':
        return DigitalHumanConfig.emotionSerious;
      case '豪放':
        return DigitalHumanConfig.emotionExcited;
      case '喜悦':
        return DigitalHumanConfig.emotionHappy;
      default:
        return DigitalHumanConfig.emotionNeutral;
    }
  }
}