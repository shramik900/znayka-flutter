// import 'package:shared_preferences/shared_preferences.dart';
import 'package:znayka/core/services/mock_services.dart';

class SaveManager {
  SaveManager._();

  static final instance = SaveManager._();
  MockSharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await MockSharedPreferences.getInstance();
  }

  Future<void> _ensurePrefs() async {
    if (_prefs == null) {
      await init();
    }
  }

  int get schoolClass {
    _ensurePrefs();
    return _prefs!.getInt('school_class') ?? 7;
  }

  Future<void> setSchoolClass(int value) async {
    await _ensurePrefs();
    await _prefs!.setInt('school_class', value);
  }

  int get stars {
    _ensurePrefs();
    return _prefs!.getInt('stars') ?? 0;
  }

  Future<void> addStars(int value) async {
    await _ensurePrefs();
    await _prefs!.setInt('stars', stars + value);
  }

  List<String> get mistakes {
    _ensurePrefs();
    return _prefs!.getStringList('mistakes') ?? <String>[];
  }

  Future<void> addMistake(String value) async {
    await _ensurePrefs();
    final items = mistakes..remove(value)..insert(0, value);
    await _prefs!.setStringList('mistakes', items.take(100).toList());
  }

  Future<void> removeMistake(String value) async {
    await _ensurePrefs();
    final items = mistakes..remove(value);
    await _prefs!.setStringList('mistakes', items);
  }

  bool get voiceEnabled {
    _ensurePrefs();
    return _prefs!.getBool('voice_enabled') ?? true;
  }

  Future<void> setVoiceEnabled(bool value) async {
    await _ensurePrefs();
    await _prefs!.setBool('voice_enabled', value);
  }

  String get curriculum {
    _ensurePrefs();
    return _prefs!.getString('curriculum') ?? 'Русская программа';
  }

  Future<void> setCurriculum(String value) async {
    await _ensurePrefs();
    await _prefs!.setString('curriculum', value);
  }
}
