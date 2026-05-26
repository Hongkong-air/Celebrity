import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/character.dart';
import '../providers/character_provider.dart';
import '../widgets/character_card.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadCharacters();
  }

  Future<void> _loadCharacters() async {
    try {
      await Provider.of<CharacterProvider>(context, listen: false).loadCharacters();
      final characterProvider = Provider.of<CharacterProvider>(context, listen: false);
      if (characterProvider.characters.isEmpty) {
        // 如果没有从API获取到数据，确保有示例数据
        characterProvider.loadCharacters(); // 这会触发示例数据加载
      }
    } catch (e) {
      setState(() {
        _hasError = true;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final characterProvider = Provider.of<CharacterProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('人类群星闪耀时'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hasError || characterProvider.characters.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history_edu,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '暂无可用的历史人物',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _loadCharacters,
                        child: const Text('重新加载'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    await _loadCharacters();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 16),
                    itemCount: characterProvider.characters.length,
                    itemBuilder: (context, index) {
                      final character = characterProvider.characters[index];
                      return CharacterCard(
                        character: character,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(character: character),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
    );
  }
}