/// 应用配置文件
/// 注意：敏感信息如API密钥应该通过环境变量或安全方式获取
/// 不要将真实的API密钥提交到版本控制中
library;

class AppConfig {
  // 豆包语音API密钥
  // 在实际部署时，应该从环境变量、本地配置文件或其他安全方式获取
  // 示例密钥格式: 5497169270... (已配置)
  static const String doubaoApiKey = '5497169270';
  
  // 豆包语音资源ID
  // 格式: seed-tts-2.0 或其他指定资源ID
  // 示例资源ID: 17DMmGdYNUYi6LxAHeykyypqxMKayjTm 或 iW46IP976yhJ4jon2kXm5uZm_9Do7b95
  static const String doubaoResourceId = '17DMmGdYNUYi6LxAHeykyypqxMKayjTm';
  
  // 后端API基础URL
  // Android模拟器使用10.0.2.2，其他平台使用localhost
  static String get apiUrl {
    // 这里可以根据平台动态设置，简化起见先使用固定值
    // 实际项目中应该根据Platform判断
    return 'http://10.0.2.2:8000';
  }
  
  // 其他配置项可以在这里添加
}