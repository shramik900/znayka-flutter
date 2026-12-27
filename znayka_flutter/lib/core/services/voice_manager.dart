// Временно используем заглушку
// import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'save_manager.dart';

enum VoiceCharacter { helper, owl }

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
    // TTS функционал временно отключен
  }

  Future<void> stop() async {
    // Временная заглушка
    // TTS функционал временно отключен
  }
}
