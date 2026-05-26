import 'package:flutter/foundation.dart';
import '../models/character.dart';
import '../services/api_service.dart';

class CharacterProvider with ChangeNotifier {
  List<Character> _characters = [];
  Character? _selectedCharacter;

  List<Character> get characters => _characters;
  Character? get selectedCharacter => _selectedCharacter;

  Future<void> loadCharacters() async {
    try {
      _characters = await ApiService().getCharacters();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading characters: $e');
      }
    }
  }

  void selectCharacter(Character character) {
    _selectedCharacter = character;
    notifyListeners();
  }

  void clearSelection() {
    _selectedCharacter = null;
    notifyListeners();
  }
}