// Временная заглушка для TTS

enum VoiceCharacter { helper, owl }

class MockVoiceManager {
  MockVoiceManager._();

  static final instance = MockVoiceManager._();

  Future<void> speak(
    String text, {
    VoiceCharacter character = VoiceCharacter.helper,
  }) async {
    // Заглушка - ничего не делаем
  }

  Future<void> stop() async {
    // Заглушка - ничего не делаем
  }
}