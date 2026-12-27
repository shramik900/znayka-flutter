// import 'package:flutter_tts/flutter_tts.dart';
import 'save_manager.dart';
import 'mock_services.dart';

enum VoiceCharacter { helper, owl }

class VoiceManager {
  VoiceManager._();

  static final instance = VoiceManager._();
  final MockFlutterTts _tts = MockFlutterTts();

  Future<void> speak(
    String text, {
    VoiceCharacter character = VoiceCharacter.helper,
  }) async {
    if (!SaveManager.instance.voiceEnabled) return;
    await _tts.setLanguage('ru-RU');
    await _tts.setSpeechRate(character == VoiceCharacter.owl ? 0.43 : 0.52);
    await _tts.setPitch(character == VoiceCharacter.owl ? 0.92 : 1.12);
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
