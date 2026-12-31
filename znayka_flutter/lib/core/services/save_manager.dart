import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SaveManager extends ChangeNotifier {
  SaveManager._();

  static final instance = SaveManager._();
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  int get schoolClass => (_prefs.getInt('school_class') ?? 7).clamp(1, 11);

  Future<void> setSchoolClass(int value) async {
    await _prefs.setInt('school_class', value.clamp(1, 11));
    notifyListeners();
  }

  int get stars => _prefs.getInt('stars') ?? 0;

  Future<void> addStars(int value) async {
    await _prefs.setInt('stars', stars + value);
    notifyListeners();
  }

  List<String> get mistakes => _prefs.getStringList('mistakes') ?? <String>[];

  Future<void> addMistake(String value) async {
    final items = mistakes
      ..remove(value)
      ..insert(0, value);
    await _prefs.setStringList('mistakes', items.take(100).toList());
    notifyListeners();
  }

  Future<void> removeMistake(String value) async {
    final items = mistakes..remove(value);
    await _prefs.setStringList('mistakes', items);
    notifyListeners();
  }

  List<String> get favorites => _prefs.getStringList('favorites') ?? <String>[];

  Future<void> toggleFavorite(String value) async {
    final items = favorites;
    if (items.contains(value)) {
      items.remove(value);
    } else {
      items.insert(0, value);
    }
    await _prefs.setStringList('favorites', items.take(100).toList());
    notifyListeners();
  }

  bool get voiceEnabled => _prefs.getBool('voice_enabled') ?? true;

  Future<void> setVoiceEnabled(bool value) async {
    await _prefs.setBool('voice_enabled', value);
    notifyListeners();
  }

  int get dailyLimitMinutes => _prefs.getInt('daily_limit_minutes') ?? 210;

  Future<void> setDailyLimitMinutes(int value) async {
    await _prefs.setInt('daily_limit_minutes', value.clamp(30, 1440).toInt());
    notifyListeners();
  }

  bool get gamesHidden => _prefs.getBool('games_hidden') ?? false;

  Future<void> setGamesHidden(bool value) async {
    await _prefs.setBool('games_hidden', value);
    notifyListeners();
  }

  String get curriculum =>
      _prefs.getString('curriculum') ?? 'Русская программа';

  Future<void> setCurriculum(String value) async {
    await _prefs.setString('curriculum', value);
    notifyListeners();
  }
}
