import 'package:flutter/foundation.dart';
import 'save_manager.dart';

enum VoiceCharacter { helper, owl, robot, cat, znayka }

class VoiceManager {
  VoiceManager._();

  static final instance = VoiceManager._();

  Future<void> speak(
    String text, {
    VoiceCharacter character = VoiceCharacter.helper,
  }) async {
    if (!SaveManager.instance.voiceEnabled) return;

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

    if (kDebugMode) {
      print('Голосовой вывод: $fullText');
    }
  }

  Future<void> stop() async {
    // TTS функционал временно отключен
  }
}
