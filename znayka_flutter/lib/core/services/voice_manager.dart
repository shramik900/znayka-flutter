// Временно используем заглушку
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/foundation.dart';
import 'save_manager.dart';

enum VoiceCharacter { helper, owl, robot, cat, znayka }

class VoiceManager {
  VoiceManager._();

  static final instance = VoiceManager._();
  // final FlutterTts _tts = FlutterTts(); - временно закомментировано

  Future<void> speak(
    String text, {
    VoiceCharacter character = VoiceCharacter.helper,
  }) async {
    // Временная заглушка
    if (!SaveManager.instance.voiceEnabled) return;
    
    // Добавляем префикс в зависимости от персонажа
    String prefix = '';
    switch (character) {
      case VoiceCharacter.robot:
        prefix = 'Робот: ';
        break;
      case VoiceCharacter.cat:
        prefix = 'Котик: ';
        break;
      case VoiceCharacter.znayka:
        prefix = 'Знайка: ';
        break;
      case VoiceCharacter.owl:
        prefix = 'Сова: ';
        break;
      case VoiceCharacter.helper:
        prefix = '';
        break;
    }
    
    final fullText = '$prefix$text';
    
    // TTS функционал временно отключен
    if (kDebugMode) {
      print('Голосовой вывод: $fullText');
    }
  }

  Future<void> stop() async {
    // Временная заглушка
    // TTS функционал временно отключен
  }
}
