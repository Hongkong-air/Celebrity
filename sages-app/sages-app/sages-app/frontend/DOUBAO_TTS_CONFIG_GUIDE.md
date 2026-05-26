# 豆包 TTS API 配置安全指南

## ⚠️ 重要安全提醒

**切勿将真实的 API 密钥提交到版本控制系统（如 Git）中！**

本项目中的 `lib/config.dart` 文件仅用于开发测试。在生产环境中，应该使用更安全的配置方式。

## 配置信息说明

### 已配置的凭证
- **API Key**: `5497169270`
- **Resource ID**: `17DMmGdYNUYi6LxAHeykyypqxMKayjTm`
- **备用 Resource ID**: `iW46IP976yhJ4jon2kXm5uZm_9Do7b95`

### API 端点
- **WebSocket 双向流式**: `wss://openspeech.bytedance.com/api/v3/tts/bidirection`
- **WebSocket 单向流式**: `wss://openspeech.bytedance.com/api/v3/tts/unidirectional/stream`
- **HTTP Chunked**: `https://openspeech.bytedance.com/api/v3/tts/unidirectional`
- **HTTP SSE**: `https://openspeech.bytedance.com/api/v3/tts/unidirectional/sse`

## 安全配置方案

### 方案一：本地配置文件（推荐用于开发）
1. 创建 `.env` 文件在项目根目录
2. 添加以下内容：
   ```env
   DOUBAO_API_KEY=your_actual_api_key_here
   DOUBAO_RESOURCE_ID=your_actual_resource_id_here
   ```
3. 修改代码读取环境变量而不是硬编码值

### 方案二：Flutter Secure Storage（推荐用于生产）
使用 `flutter_secure_storage` 包安全存储敏感信息。

### 方案三：后端代理（最安全）
将 TTS 请求通过后端代理，避免前端直接暴露 API 密钥。

## 使用说明

1. **安装依赖**：
   ```bash
   cd sages-app/sages-app/frontend
   flutter pub get
   ```

2. **启动应用**：
   ```bash
   flutter run
   ```

3. **测试 TTS 功能**：
   - 与李白、杜甫等历史人物对话
   - AI 回复消息右侧会显示播放按钮
   - 点击即可听到对应人物声线朗读

## 故障排查

### 常见错误
- **WebSocket 连接失败**: 检查 API Key 和 Resource ID 是否正确
- **音频播放失败**: 确认网络连接正常，服务器返回有效音频数据
- **超时错误**: 默认 30 秒超时，长文本可能需要更长时间

### 调试方法
启用 debug 模式查看详细日志：
```dart
// 在 doubao_tts_service.dart 中已包含 debugPrint 语句
```

## 版本兼容性

- **Flutter SDK**: ^3.5.4
- **audioplayers**: ^6.1.0  
- **web_socket_channel**: ^3.0.0

## 注意事项

1. **配额限制**: 豆包 TTS API 可能有调用次数或流量限制
2. **网络要求**: 需要稳定的网络连接以维持 WebSocket
3. **音频格式**: 当前支持 MP3 格式，采样率 24kHz
4. **人物声线**: 古代人物统一使用古风男声 `BV402_streaming`

---
**最后更新**: 2026-04-28  
**配置状态**: 已完成基础配置，可用于开发测试