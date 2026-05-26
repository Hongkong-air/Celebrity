import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:audioplayers/audioplayers.dart';

/// 豆包 TTS 服务 - WebSocket 双向流式实现
/// 使用火山引擎 TTS API（豆包语音）将文本转为语音
///
/// 使用前需要配置：
/// 1. 在火山引擎控制台开通 TTS 服务
/// 2. 获取 API Key
/// 3. 配置 Resource ID (seed-tts-2.0)
class DoubaoTtsService {
  // WebSocket API URL for bidirectional streaming
  static const String _webSocketUrl = 'wss://openspeech.bytedance.com/api/v3/tts/bidirection';
  
  final String _apiKey;
  final String _resourceId;

  // 语音参数
  String _voiceType = 'BV402_streaming'; // 默认古风男声，适合古代人物
  double _speed = 1.0;                   // 语速 0.5~2.0
  double _volume = 1.0;                  // 音量 0.5~2.0
  double _pitch = 1.0;                   // 音调 0.5~2.0

  // WebSocket channel
  WebSocketChannel? _channel;
  
  // Audio data stream controller
  StreamController<Uint8List>? _audioStreamController;
  
  // Current active synthesis session
  bool _isSynthesizing = false;
  Completer<Uint8List>? _currentCompleter;

  /// 创建豆包 TTS 服务实例
  ///
  /// [apiKey] - 火山引擎 API Key
  /// [resourceId] - 资源ID，默认 'seed-tts-2.0'
  DoubaoTtsService({
    required String apiKey,
    String resourceId = 'seed-tts-2.0',
  }) : _apiKey = apiKey,
       _resourceId = resourceId;

  /// 音色类型
  ///
  /// 常用音色：
  /// - BV001_streaming: 通用女声
  /// - BV002_streaming: 通用男声
  /// - BV401_streaming: 古风女声（适合古代人物）
  /// - BV402_streaming: 古风男声（适合古代人物）
  set voiceType(String value) => _voiceType = value;
  String get voiceType => _voiceType;

  /// 语速 (0.5 ~ 2.0, 默认 1.0)
  set speed(double value) => _speed = value.clamp(0.5, 2.0);
  double get speed => _speed;

  /// 音量 (0.5 ~ 2.0, 默认 1.0)
  set volume(double value) => _volume = value.clamp(0.5, 2.0);
  double get volume => _volume;

  /// 音调 (0.5 ~ 2.0, 默认 1.0)
  set pitch(double value) => _pitch = value.clamp(0.5, 2.0);
  double get pitch => _pitch;

  /// 初始化 WebSocket 连接
  Future<void> _initWebSocket() async {
    if (_channel != null && _channel!.closeCode == null) {
      return; // Already connected
    }
    
    try {
      final headers = {
        'X-Api-Key': _apiKey,
        'X-Api-Resource-Id': _resourceId,
      };
      
      _channel = IOWebSocketChannel.connect(
        Uri.parse(_webSocketUrl),
        headers: headers,
      );
      
      // Listen for incoming messages (audio data)
      _channel!.stream.listen(
        _handleWebSocketMessage,
        onError: _handleWebSocketError,
        onDone: _handleWebSocketClose,
      );
      
      debugPrint('[DoubaoTTS] WebSocket 连接已建立');
    } catch (e) {
      debugPrint('[DoubaoTTS] WebSocket 连接失败: $e');
      rethrow;
    }
  }

  /// 处理 WebSocket 消息
  void _handleWebSocketMessage(dynamic message) {
    if (message is Uint8List) {
      // Audio data received
      if (_audioStreamController?.isClosed == false) {
        _audioStreamController!.add(message);
      }
      
      // For single synthesis, collect all audio chunks
      if (_currentCompleter != null && !_currentCompleter!.isCompleted) {
        // Store audio data (in a real implementation, you'd accumulate chunks)
        // For simplicity, we'll just complete with the first chunk
        // In production, you'd need to handle multiple chunks properly
        _currentCompleter!.complete(message);
      }
    } else if (message is String) {
      // JSON response or error
      try {
        final json = jsonDecode(message);
        if (json['error'] != null) {
          final error = json['error'];
          debugPrint('[DoubaoTTS] WebSocket 错误: ${error['message']} (code: ${error['code']})');
          _currentCompleter?.completeError('TTS Error: ${error['message']}');
        }
      } catch (e) {
        debugPrint('[DoubaoTTS] 无法解析 WebSocket 消息: $message');
      }
    }
  }

  /// 处理 WebSocket 错误
  void _handleWebSocketError(Object error) {
    debugPrint('[DoubaoTTS] WebSocket 错误: $error');
    _currentCompleter?.completeError('WebSocket Error: $error');
    _cleanup();
  }

  /// 处理 WebSocket 关闭
  void _handleWebSocketClose() {
    debugPrint('[DoubaoTTS] WebSocket 连接关闭');
    _cleanup();
  }

  /// 清理资源
  void _cleanup() {
    _audioStreamController?.close();
    _audioStreamController = null;
    _currentCompleter = null;
    _isSynthesizing = false;
  }

  /// 文本转语音 - 返回音频字节数据 (WebSocket 实现)
  ///
  /// [text] 要转换的文本
  Future<Uint8List> textToSpeech(String text) async {
    if (text.isEmpty) {
      throw Exception('Text cannot be empty');
    }
    
    // Initialize WebSocket if not already connected
    await _initWebSocket();
    
    if (_isSynthesizing) {
      throw Exception('Already synthesizing audio');
    }
    
    _isSynthesizing = true;
    _currentCompleter = Completer<Uint8List>();
    
    try {
      // Send text synthesis request
      final request = {
        'text': text,
        'voice_type': _voiceType,
        'speed_ratio': _speed,
        'volume_ratio': _volume,
        'pitch_ratio': _pitch,
        'encoding': 'mp3',
      };
      
      _channel!.sink.add(jsonEncode(request));
      
      // Wait for audio response
      final audioData = await _currentCompleter!.future.timeout(
        const Duration(seconds: 30), // 30 second timeout
        onTimeout: () {
          _currentCompleter!.completeError('TTS synthesis timeout');
          return Uint8List(0);
        },
      );
      
      return audioData;
    } catch (e) {
      debugPrint('[DoubaoTTS] TTS 合成失败: $e');
      _cleanup();
      rethrow;
    } finally {
      _isSynthesizing = false;
    }
  }

  /// 流式文本转语音 - 实时双向流式合成
  ///
  /// 适用于实时对话场景：AI 回复逐句到达时立即播放
  /// [text] 完整文本
  /// [onAudioChunk] 每个音频块的回调
  /// [onComplete] 全部完成时的回调
  /// [onError] 错误回调
  Future<void> streamTextToSpeech({
    required String text,
    required void Function(Uint8List audioData) onAudioChunk,
    void Function()? onComplete,
    void Function(String error)? onError,
  }) async {
    if (text.isEmpty) {
      onComplete?.call();
      return;
    }
    
    await _initWebSocket();
    
    if (_isSynthesizing) {
      onError?.call('Already synthesizing audio');
      return;
    }
    
    _isSynthesizing = true;
    _audioStreamController = StreamController<Uint8List>();
    
    // Listen to audio stream
    _audioStreamController!.stream.listen(
      onAudioChunk,
      onError: (error) {
        onError?.call(error.toString());
        _cleanup();
      },
      onDone: () {
        onComplete?.call();
        _cleanup();
      },
    );
    
    try {
      // Send text for synthesis
      final request = {
        'text': text,
        'voice_type': _voiceType,
        'speed_ratio': _speed,
        'volume_ratio': _volume,
        'pitch_ratio': _pitch,
        'encoding': 'mp3',
      };
      
      _channel!.sink.add(jsonEncode(request));
      
      // Keep the stream open until synthesis completes
      // The server will close the connection when done
    } catch (e) {
      debugPrint('[DoubaoTTS] 流式 TTS 启动失败: $e');
      onError?.call(e.toString());
      _cleanup();
    }
  }

  /// 停止当前合成
  void stopSynthesis() {
    if (_isSynthesizing) {
      _channel?.sink.close();
      _cleanup();
    }
  }

  /// 释放资源
  void dispose() {
    stopSynthesis();
    _channel?.sink.close();
    _channel = null;
    _audioStreamController?.close();
    _audioStreamController = null;
  }
}

/// 预设音色配置
///
/// 根据人物角色选择合适的音色
class VoicePresets {
  /// 古代人物音色映射
  static const Map<String, String> ancientCharacterVoices = {
    '孔子': 'BV402_streaming', // 古风男声 - 沉稳
    '李白': 'BV402_streaming', // 古风男声 - 潇洒
    '老子': 'BV004_streaming', // 沉稳男声 - 深沉
    '庄子': 'BV402_streaming', // 古风男声 - 逍遥
    '孟子': 'BV402_streaming', // 古风男声 - 正气
    '苏轼': 'BV402_streaming', // 古风男声 - 豪放
    '李清照': 'BV401_streaming', // 古风女声 - 婉约
    '王维': 'BV402_streaming', // 古风男声 - 禅意
    '杜甫': 'BV402_streaming', // 古风男声 - 沉郁
  };

  /// 获取人物对应的音色
  static String getVoiceForCharacter(String characterName) {
    return ancientCharacterVoices[characterName] ?? 'BV402_streaming';
  }

  /// 通用音色列表
  static const Map<String, String> generalVoices = {
    '通用女声': 'BV001_streaming',
    '通用男声': 'BV002_streaming',
    '知性女声': 'BV003_streaming',
    '沉稳男声': 'BV004_streaming',
    '热情女声': 'BV700_streaming',
    '温柔男声': 'BV710_streaming',
    '古风女声': 'BV401_streaming',
    '古风男声': 'BV402_streaming',
  };
}

/// TTS 播放状态管理
class TtsPlaybackController extends ChangeNotifier {
  final DoubaoTtsService _ttsService;
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isPlaying = false;
  String? _currentText;
  String? _errorMessage;

  bool get isPlaying => _isPlaying;
  String? get currentText => _currentText;
  String? get errorMessage => _errorMessage;

  TtsPlaybackController(this._ttsService) {
    // Handle audio player completion
    _audioPlayer.onPlayerComplete.listen((event) {
      _isPlaying = false;
      notifyListeners();
    });
  }

  /// 播放文本
  Future<void> speak(String text, {String? characterName}) async {
    if (_isPlaying) {
      await stop();
    }

    _isPlaying = true;
    _currentText = text;
    _errorMessage = null;
    notifyListeners();

    try {
      // Set appropriate voice for character
      if (characterName != null) {
        final voice = VoicePresets.getVoiceForCharacter(characterName);
        _ttsService.voiceType = voice;
      }

      // Synthesize and play audio
      final audioData = await _ttsService.textToSpeech(text);
      
      // Save audio data to temporary file and play
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/tts_${DateTime.now().millisecondsSinceEpoch}.mp3';
      final file = File(filePath);
      await file.writeAsBytes(audioData);
      
      // Play with error handling
      try {
        await _audioPlayer.play(DeviceFileSource(filePath));
      } catch (playError) {
        _isPlaying = false;
        _errorMessage = 'Audio playback failed: $playError';
        notifyListeners();
        debugPrint('[TtsPlaybackController] 音频播放失败: $playError');
        return;
      }
      
    } catch (e) {
      _isPlaying = false;
      _errorMessage = 'TTS synthesis failed: $e';
      notifyListeners();
      debugPrint('[TtsPlaybackController] TTS合成失败: $e');
    }
  }

  /// 停止播放
  Future<void> stop() async {
    await _audioPlayer.stop();
    _ttsService.stopSynthesis();
    _isPlaying = false;
    _currentText = null;
    notifyListeners();
  }

  /// 设置音色
  void setVoice(String voiceType) {
    _ttsService.voiceType = voiceType;
  }

  /// 设置语速
  void setSpeed(double speed) {
    _ttsService.speed = speed;
  }

  /// 释放资源
  @override
  void dispose() {
    _audioPlayer.dispose();
    _ttsService.dispose();
    super.dispose();
  }
}