import 'package:shared_preferences/shared_preferences.dart';

class SaveManager {
  SaveManager._();
  static final instance = SaveManager._();
  late SharedPreferences _prefs;
  Future<void> init() async { _prefs = await SharedPreferences.getInstance(); }
  int get schoolClass => _prefs.getInt('school_class') ?? 7;
  Future<void> setSchoolClass(int value) => _prefs.setInt('school_class', value);
  int get stars => _prefs.getInt('stars') ?? 0;
  Future<void> addStars(int value) => _prefs.setInt('stars', stars + value);
  List<String> get mistakes => _prefs.getStringList('mistakes') ?? <String>[];
  Future<void> addMistake(String value) async {
    final items = mistakes..remove(value)..insert(0, value);
    await _prefs.setStringList('mistakes', items.take(100).toList());
  }
  Future<void> removeMistake(String value) async {
    final items = mistakes..remove(value);
    await _prefs.setStringList('mistakes', items);
  }
  bool get voiceEnabled => _prefs.getBool('voice_enabled') ?? true;
  Future<void> setVoiceEnabled(bool value) => _prefs.setBool('voice_enabled', value);
  String get curriculum => _prefs.getString('curriculum') ?? 'Русская программа';
  Future<void> setCurriculum(String value) => _prefs.setString('curriculum', value);
}
