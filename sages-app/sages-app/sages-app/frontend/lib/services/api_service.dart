import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/character.dart';
import '../models/message.dart';

class ApiService {
  // 根据运行环境自动选择正确的 baseURL
  static String get _baseUrl {
    // 在 Web 环境中使用 localhost，在移动设备中使用 10.0.2.2
    if (kIsWeb) {
      return 'http://localhost:8000';
    } else {
      return 'http://10.0.2.2:8000'; // Android emulator → host
    }
  }
  
  // 获取所有可对话的历史人物
  Future<List<Character>> getCharacters() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/api/v1/characters'));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => Character.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load characters');
      }
    } catch (e) {
      // 如果后端未实现，返回示例数据
      return _getSampleCharacters();
    }
  }

  // 发送消息并获取回复
  Future<Message> sendMessage(String characterId, String message) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/v1/chat'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'character_id': characterId,
          'message': message,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Message.fromJson(data);
      } else {
        throw Exception('Failed to send message');
      }
    } catch (e) {
      // 如果后端未实现，返回更智能的模拟回复
      return _getSimulatedResponse(characterId, message);
    }
  }

  // 获取智能模拟回复
  Message _getSimulatedResponse(String characterId, String message) {
    final responses = {
      'confucius': [
        '吾闻汝言，甚善。然此事需深思熟虑，不可轻率而行。',
        '君子务本，本立而道生。汝之所问，当以仁义为先。',
        '学而时习之，不亦说乎？有朋自远方来，不亦乐乎？',
        '己所不欲，勿施于人。此乃处世之道也。',
        '三人行，必有我师焉。择其善者而从之，其不善者而改之。',
        '知之为知之，不知为不知，是知也。',
        '温故而知新，可以为师矣。',
        '君子坦荡荡，小人长戚戚。',
      ],
      'laozi': [
        '道可道，非常道。名可名，非常名。',
        '上善若水，水善利万物而不争。',
        '无为而无不为，顺其自然而已。',
        '知足不辱，知止不殆，可以长久。',
        '大音希声，大象无形，道隐无名。',
        '天下难事，必作于易；天下大事，必作于细。',
        '治大国若烹小鲜。',
        '祸兮福之所倚，福兮祸之所伏。',
      ],
      'mencius': [
        '人性之善也，犹水之就下也。',
        '民为贵，社稷次之，君为轻。',
        '天时不如地利，地利不如人和。',
        '富贵不能淫，贫贱不能移，威武不能屈，此之谓大丈夫。',
        '生于忧患，死于安乐。',
        '老吾老以及人之老，幼吾幼以及人之幼。',
        '得道者多助，失道者寡助。',
        '尽其心者，知其性也。知其性，则知天矣。',
      ],
      'zhuangzi': [
        '吾生也有涯，而知也无涯。以有涯随无涯，殆已！',
        '相濡以沫，不如相忘于江湖。',
        '至人无己，神人无功，圣人无名。',
        '井蛙不可以语于海者，拘于虚也；夏虫不可以语于冰者，笃于时也。',
        '逍遥游于无穷之地，齐物论于大道之中。',
        '天地与我并生，而万物与我为一。',
        '泉涸，鱼相与处于陆，相呴以湿，相濡以沫，不如相忘于江湖。',
        '庖丁解牛，技进乎道矣。',
      ],
    };
    
    final characterResponses = responses[characterId] ?? responses['confucius']!;
    final randomIndex = DateTime.now().millisecondsSinceEpoch % characterResponses.length;
    
    // 简单的关键词匹配（可选）
    if (message.contains('仁') || message.contains('道德')) {
      return Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: characterId == 'confucius' 
            ? '仁者爱人，克己复礼为仁。' 
            : '道法自然，无为而治。',
        type: MessageType.character,
        timestamp: DateTime.now(),
        characterId: characterId,
      );
    }
    
    if (message.contains('学习') || message.contains('教育')) {
      return Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: characterId == 'confucius'
            ? '学而不思则罔，思而不学则殆。'
            : '吾生也有涯，而知也无涯。',
        type: MessageType.character,
        timestamp: DateTime.now(),
        characterId: characterId,
      );
    }
    
    return Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: characterResponses[randomIndex],
      type: MessageType.character,
      timestamp: DateTime.now(),
      characterId: characterId,
    );
  }

  // 获取示例人物数据（用于开发阶段）
  List<Character> _getSampleCharacters() {
    return [
      Character(
        id: 'confucius',
        name: '孔子',
        dynasty: '春秋时期',
        description: '中国古代思想家、教育家，儒家学派创始人。主张仁、义、礼、智、信，强调道德修养和社会秩序。',
        avatarUrl: '',
        specialties: ['哲学', '教育', '政治', '伦理'],
        voiceId: 'confucius_voice',
      ),
      Character(
        id: 'laozi',
        name: '老子',
        dynasty: '春秋时期',
        description: '道家学派创始人，著有《道德经》。主张无为而治，顺其自然，强调道法自然的哲学思想。',
        avatarUrl: '',
        specialties: ['哲学', '道家思想', '宇宙观'],
        voiceId: 'laozi_voice',
      ),
      Character(
        id: 'mencius',
        name: '孟子',
        dynasty: '战国时期',
        description: '儒家学派重要代表人物，继承和发展了孔子的思想，提出性善论和民贵君轻的政治理念。',
        avatarUrl: '',
        specialties: ['哲学', '政治', '人性论'],
        voiceId: 'mencius_voice',
      ),
      Character(
        id: 'zhuangzi',
        name: '庄子',
        dynasty: '战国时期',
        description: '道家学派代表人物，著有《庄子》。主张逍遥自在，齐物论，强调精神自由和超越世俗。',
        avatarUrl: '',
        specialties: ['哲学', '道家思想', '文学'],
        voiceId: 'zhuangzi_voice',
      ),
    ];
  }
}