class DigitalHumanConfig {
  static const int assetServerPort = 8080;
  static const String defaultCharacterName = '孔子';
  static const String libaiCharacterName = '李白';
  static const String kongziCharacterName = '孔子';
  
  // WebView相关配置
  static const bool enableJavascript = true;
  static const bool debuggingEnabled = true;
  
  // 数字人状态常量
  static const String statusIdle = 'idle';
  static const String statusSpeaking = 'speaking';
  static const String statusThinking = 'thinking';
  static const String statusLoading = 'loading';
  static const String statusError = 'error';
  
  // 动画名称常量
  static const String animationIdle = 'idle';
  static const String animationSpeak = 'speak';
  static const String animationThink = 'think';
  static const String animationGreet = 'greet';
  
  // 情感类型常量
  static const String emotionNeutral = 'neutral';
  static const String emotionHappy = 'happy';
  static const String emotionSerious = 'serious';
  static const String emotionThoughtful = 'thoughtful';
  static const String emotionExcited = 'excited';
}