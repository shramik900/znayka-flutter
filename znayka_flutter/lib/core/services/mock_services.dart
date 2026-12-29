import 'dart:async';

/// Заглушка для SharedPreferences
class MockSharedPreferences {
  static Future<MockSharedPreferences> getInstance() async => MockSharedPreferences();
  
  // Методы для работы с данными
  Future<bool> setString(String key, String value) async => true;
  String? getString(String key) => 'default';
  Future<bool> setInt(String key, int value) async => true;
  int? getInt(String key) => 0;
  Future<bool> setBool(String key, bool value) async => true;
  bool? getBool(String key) => true;
  Future<bool> setStringList(String key, List<String> value) async => true;
  List<String>? getStringList(String key) => <String>[];
  Future<bool> remove(String key) async => true;
  Future<bool> clear() async => true;
}

/// Заглушка для FlutterTts
class MockFlutterTts {
  Future<bool> speak(String text) async => true;
  Future<bool> stop() async => true;
  Future<bool> setLanguage(String language) async => true;
  Future<bool> setSpeechRate(double rate) async => true;
  Future<bool> setPitch(double pitch) async => true;
}