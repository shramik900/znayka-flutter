import 'package:shared_preferences/shared_preferences.dart';

class SaveManager {
  SaveManager._();

  static final instance = SaveManager._();
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  int get schoolClass => _prefs.getInt('school_class') ?? 7;

  Future<void> setSchoolClass(int value) async {
    await _prefs.setInt('school_class', value);
  }

  int get stars => _prefs.getInt('stars') ?? 0;

  Future<void> addStars(int value) async {
    await _prefs.setInt('stars', stars + value);
  }

  List<String> get mistakes => _prefs.getStringList('mistakes') ?? <String>[];

  Future<void> addMistake(String value) async {
    final items = mistakes..remove(value)..insert(0, value);
    await _prefs.setStringList('mistakes', items.take(100).toList());
  }

  Future<void> removeMistake(String value) async {
    final items = mistakes..remove(value);
    await _prefs.setStringList('mistakes', items);
  }

  List<String> get masteredTopics =>
      _prefs.getStringList('mastered_topics') ?? <String>[];

  String _topicKey(String subject, int grade, String topic) =>
      '${grade}_${Uri.encodeComponent(subject)}_${Uri.encodeComponent(topic)}';

  bool isTopicMastered(String subject, int grade, String topic) =>
      masteredTopics.contains(_topicKey(subject, grade, topic));

  int topicAttempts(String subject, int grade, String topic) =>
      _prefs.getInt('attempts_${_topicKey(subject, grade, topic)}') ?? 0;

  /// A topic is mastered only after at least five attempts with 80% accuracy.
  /// Merely opening a lesson never marks it as completed.
  Future<void> recordTopicAttempt({
    required String subject,
    required int grade,
    required String topic,
    required bool correct,
  }) async {
    final key = _topicKey(subject, grade, topic);
    final attemptsKey = 'attempts_$key';
    final correctKey = 'correct_$key';
    final attempts = (_prefs.getInt(attemptsKey) ?? 0) + 1;
    final correctCount = (_prefs.getInt(correctKey) ?? 0) + (correct ? 1 : 0);
    await _prefs.setInt(attemptsKey, attempts);
    await _prefs.setInt(correctKey, correctCount);

    final mastered = masteredTopics;
    if (attempts >= 5 && correctCount / attempts >= .8) {
      if (!mastered.contains(key)) {
        mastered.add(key);
        await _prefs.setStringList('mastered_topics', mastered);
      }
    } else if (!correct && mastered.remove(key)) {
      await _prefs.setStringList('mastered_topics', mastered);
    }

    final intervalDays = correct ? (correctCount >= 4 ? 14 : correctCount >= 2 ? 3 : 1) : 1;
    await _prefs.setInt(
      'review_due_$key',
      DateTime.now().add(Duration(days: intervalDays)).millisecondsSinceEpoch,
    );
  }

  List<String> get topicsDueForReview {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _prefs.getKeys()
        .where((key) => key.startsWith('review_due_'))
        .where((key) => (_prefs.getInt(key) ?? now + 1) <= now)
        .map((key) => key.substring('review_due_'.length))
        .toList();
  }

  String? getDraft(String key) => _prefs.getString(key);

  Future<void> setDraft(String key, String value) async {
    if (value.isEmpty) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, value);
    }
  }

  bool get voiceEnabled => _prefs.getBool('voice_enabled') ?? true;

  Future<void> setVoiceEnabled(bool value) async {
    await _prefs.setBool('voice_enabled', value);
  }

  String get curriculum => _prefs.getString('curriculum') ?? 'Русская программа';

  Future<void> setCurriculum(String value) async {
    await _prefs.setString('curriculum', value);
  }
}
