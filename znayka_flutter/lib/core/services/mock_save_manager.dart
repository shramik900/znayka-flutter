// Временная заглушка для SharedPreferences

class MockSaveManager {
  static final instance = MockSaveManager._();

  MockSaveManager._();

  int get schoolClass => 7;

  Future<void> setSchoolClass(int value) async {}

  int get stars => 0;

  Future<void> addStars(int value) async {}

  List<String> get mistakes => <String>[];

  Future<void> addMistake(String value) async {}

  Future<void> removeMistake(String value) async {}

  bool get voiceEnabled => true;

  Future<void> setVoiceEnabled(bool value) async {}

  String get curriculum => 'Русская программа';

  Future<void> setCurriculum(String value) async {}
}

// Временная заглушка для SharedPreferences
class MockSharedPreferences {
  static Future<MockSharedPreferences> getInstance() async => MockSharedPreferences();
  
  int getInt(String key) => 0;
  Future<bool> setInt(String key, int value) async => true;
  
  String getString(String key) => '';
  Future<bool> setString(String key, String value) async => true;
  
  List<String> getStringList(String key) => <String>[];
  Future<bool> setStringList(String key, List<String> value) async => true;
  
  bool getBool(String key) => true;
  Future<bool> setBool(String key, bool value) async => true;
}