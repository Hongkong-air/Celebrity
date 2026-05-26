import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:sages_app/core/services/js_bridge_service.dart';
import 'package:sages_app/core/constants/digital_human_config.dart';
import 'package:sages_app/features/digital_human/presentation/widgets/loading_overlay.dart';
import 'package:sages_app/features/digital_human/presentation/widgets/error_fallback.dart';

class DigitalHumanWebView extends StatefulWidget {
  final String characterName;
  
  const DigitalHumanWebView({
    Key? key,
    required this.characterName,
  }) : super(key: key);
  
  @override
  State<DigitalHumanWebView> createState() => _DigitalHumanWebViewState();
}

class _DigitalHumanWebViewState extends State<DigitalHumanWebView> {
  late WebViewController _webViewController;
  JsBridgeService? _jsBridge;
  bool _isLoading = true;
  bool _hasError = false;
  String _webUrl = '';
  
  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }
  
  Future<void> _initializeWebView() async {
    // 等待本地服务器启动后设置URL
    _webUrl = 'http://localhost:${DigitalHumanConfig.assetServerPort}/digital_human/index.html?character=${widget.characterName}';
    
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
              _hasError = false;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            // 初始化JS桥接
            _jsBridge = JsBridgeService(_webViewController.runJavascript);
            _jsBridge!.notifyReady();
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              _isLoading = false;
              _hasError = true;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(_webUrl));
  }
  
  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return ErrorFallback(
        onRetry: _initializeWebView,
        characterName: widget.characterName,
      );
    }
    
    return Stack(
      children: [
        WebViewWidget(controller: _webViewController),
        if (_isLoading) LoadingOverlay(),
      ],
    );
  }
  
  // 提供给外部调用的方法
  Future<void> speakText(String text, String ttsPrompt) async {
    if (_jsBridge != null && !_hasError) {
      await _jsBridge!.speakText(text, ttsPrompt);
    }
  }
  
  Future<void> updateEmotion(String emotion) async {
    if (_jsBridge != null && !_hasError) {
      await _jsBridge!.updateEmotion(emotion);
    }
  }
  
  Future<void> playAnimation(String animationName) async {
    if (_jsBridge != null && !_hasError) {
      await _jsBridge!.playAnimation(animationName);
    }
  }
}