import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/message.dart';
import '../services/doubao_tts_service.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final String? characterName;

  const MessageBubble({
    super.key,
    required this.message,
    this.characterName,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.type == MessageType.user;
    final backgroundColor = isUser ? Colors.blue : Colors.grey[200];
    final textColor = isUser ? Colors.white : Colors.black87;
    final alignment = isUser ? Alignment.centerRight : Alignment.centerLeft;

    // For AI messages, show TTS play button
    if (!isUser) {
      return Align(
        alignment: alignment,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isUser ? 18 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 18),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Text(
                  message.content,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
              ),
              // TTS Play button for AI messages
              IconButton(
                icon: Icon(
                  Provider.of<TtsPlaybackController>(context).isPlaying && 
                  Provider.of<TtsPlaybackController>(context).currentText == message.content
                    ? Icons.stop
                    : Icons.play_arrow,
                  color: textColor,
                  size: 20,
                ),
                onPressed: () {
                  final ttsController = Provider.of<TtsPlaybackController>(context, listen: false);
                  if (ttsController.isPlaying && ttsController.currentText == message.content) {
                    ttsController.stop();
                  } else {
                    ttsController.speak(message.content, characterName: characterName);
                  }
                },
                padding: EdgeInsets.zero,
                constraints: BoxConstraints.tight(Size(32, 32)),
              ),
            ],
          ),
        ),
      );
    }

    // User messages without TTS button
    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
        ),
        child: Text(
          message.content,
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}