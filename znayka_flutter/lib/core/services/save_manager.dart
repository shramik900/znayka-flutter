import 'package:shared_preferences/shared_preferences.dart';

class SaveManager {
  SaveManager._();

  static final instance = SaveManager._();

  static SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  int get stars {
    return _prefs?.getInt('stars') ?? 0;
  }

  Future<void> addStars(int value) async {
    await _prefs?.setInt('stars', (_prefs?.getInt('stars') ?? 0) + value);
  }

  bool get voiceEnabled {
    return _prefs?.getBool('voiceEnabled') ?? true;
  }

  Future<void> setVoiceEnabled(bool value) async {
    await _prefs?.setBool('voiceEnabled', value);
  }

  String get curriculum {
    return _prefs?.getString('curriculum') ?? 'Русская программа';
  }

  Future<void> setCurriculum(String value) async {
    await _prefs?.setString('curriculum', value);
  }

  int get schoolClass {
    return _prefs?.getInt('schoolClass') ?? 7;
  }

  Future<void> setSchoolClass(int value) async {
    await _prefs?.setInt('schoolClass', value);
  }

  List<String> get mistakes {
    return _prefs?.getStringList('mistakes') ?? <String>[];
  }

  Future<void> addMistake(String value) async {
    final current = _prefs?.getStringList('mistakes') ?? <String>[];
    current.add(value);
    await _prefs?.setStringList('mistakes', current);
  }

  Future<void> removeMistake(String value) async {
    final current = _prefs?.getStringList('mistakes') ?? <String>[];
    current.remove(value);
    await _prefs?.setStringList('mistakes', current);
  }
}
