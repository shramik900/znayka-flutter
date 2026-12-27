// Временно используем заглушку
// import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SaveManager {
  SaveManager._();

  static final instance = SaveManager._();
  // SharedPreferences? _prefs; - временно закомментировано

  Future<void> init() async {
    // Временно закомментировано
    // _prefs = await SharedPreferences.getInstance();
  }

  Future<void> _ensurePrefs() async {
    // Временно закомментировано
    // if (_prefs == null) {
    //   await init();
    // }
  }

  int get schoolClass {
    // Временная заглушка
    return 7;
  }

  Future<void> setSchoolClass(int value) async {
    // Временная заглушка
  }

  int get stars {
    // Временная заглушка
    return 0;
  }

  Future<void> addStars(int value) async {
    // Временная заглушка
  }

  List<String> get mistakes {
    // Временная заглушка
    return <String>[];
  }

  Future<void> addMistake(String value) async {
    // Временная заглушка
  }

  Future<void> removeMistake(String value) async {
    // Временная заглушка
  }

  bool get voiceEnabled {
    // Временная заглушка
    return true;
  }

  Future<void> setVoiceEnabled(bool value) async {
    // Временная заглушка
  }

  String get curriculum {
    // Временная заглушка
    return 'Русская программа';
  }

  Future<void> setCurriculum(String value) async {
    // Временная заглушка
  }
}
