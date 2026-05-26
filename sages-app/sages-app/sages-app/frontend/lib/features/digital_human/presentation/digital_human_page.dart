import 'package:flutter/material.dart';
import 'package:sages_app/features/digital_human/presentation/widgets/digital_human_webview.dart';
import 'package:sages_app/features/chat/presentation/chat_input_bar.dart';

class DigitalHumanPage extends StatefulWidget {
  final String characterName;
  
  const DigitalHumanPage({
    Key? key,
    required this.characterName,
  }) : super(key: key);
  
  @override
  State<DigitalHumanPage> createState() => _DigitalHumanPageState();
}

class _DigitalHumanPageState extends State<DigitalHumanPage> {
  final TextEditingController _textController = TextEditingController();
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: DigitalHumanWebView(
              characterName: widget.characterName,
            ),
          ),
          ChatInputBar(
            onSendMessage: _handleSendMessage,
            textController: _textController,
          ),
        ],
      ),
    );
  }
  
  void _handleSendMessage(String message) {
    // 这里会调用chat_service来处理消息发送
    // 具体实现在chat_service.dart中
  }
  
  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}