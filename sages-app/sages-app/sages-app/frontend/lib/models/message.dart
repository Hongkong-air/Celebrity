enum MessageType { user, character }

class Message {
  final String id;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final String? characterId;

  Message({
    required this.id,
    required this.content,
    required this.type,
    required this.timestamp,
    this.characterId,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      content: json['content'],
      type: json['type'] == 'user' ? MessageType.user : MessageType.character,
      timestamp: DateTime.parse(json['timestamp']),
      characterId: json['character_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'type': type == MessageType.user ? 'user' : 'character',
      'timestamp': timestamp.toIso8601String(),
      'character_id': characterId,
    };
  }
}