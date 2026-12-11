import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SaveManager {
  SaveManager._();

  static final instance = SaveManager._();
  static const int backupSchemaVersion = 1;
  static const int maxBackupBytes = 4 * 1024 * 1024;

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  int get schoolClass => _prefs.getInt('school_class') ?? 7;

  Future<void> setSchoolClass(int value) async {
    if (value < 1 || value > 11) {
      throw ArgumentError.value(value, 'value', 'Класс должен быть от 1 до 11');
    }
    await _prefs.setInt('school_class', value);
  }

  int get stars => _prefs.getInt('stars') ?? 0;

  int gameBestScore(String gameId) =>
      _prefs.getInt('game_best_${Uri.encodeComponent(gameId)}') ?? 0;

  int gameCompletedLevels(String gameId) =>
      (_prefs.getStringList('game_levels_${Uri.encodeComponent(gameId)}') ?? <String>[]).length;

  /// Awards one star the first time a level is completed; repeated plays do not farm stars.
  Future<bool> recordGameLevelCompletion({
    required String gameId,
    required int level,
    required int score,
  }) async {
    if (gameId.trim().isEmpty || level < 1 || score < 0) {
      throw ArgumentError('Некорректный результат игры');
    }
    final id = Uri.encodeComponent(gameId);
    final key = 'game_levels_$id';
    final completed = _prefs.getStringList(key) ?? <String>[];
    final levelId = level.toString();
    final isFirstCompletion = !completed.contains(levelId);
    if (isFirstCompletion) {
      completed.add(levelId);
      await _prefs.setStringList(key, completed);
      await addStars(1);
    }
    final bestKey = 'game_best_$id';
    if (score > (_prefs.getInt(bestKey) ?? 0)) {
      await _prefs.setInt(bestKey, score);
    }
    return isFirstCompletion;
  }

  Future<void> addStars(int value) async {
    if (value < 0) throw ArgumentError.value(value, 'value');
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
      (_prefs.getStringList('questions_${_topicKey(subject, grade, topic)}') ?? <String>[]).length;

  /// Mastery requires five distinct questions and at least 80% correct.
  /// Repeating one question cannot complete a topic.
  Future<void> recordTopicAttempt({
    required String subject,
    required int grade,
    required String topic,
    required String questionId,
    required bool correct,
  }) async {
    final key = _topicKey(subject, grade, topic);
    final questionKey = Uri.encodeComponent(questionId);
    final questionsKey = 'questions_$key';
    final correctKey = 'correct_questions_$key';
    final questions = _prefs.getStringList(questionsKey) ?? <String>[];
    final correctQuestions = _prefs.getStringList(correctKey) ?? <String>[];
    if (!questions.contains(questionKey)) questions.add(questionKey);
    if (correct) {
      if (!correctQuestions.contains(questionKey)) correctQuestions.add(questionKey);
    } else {
      correctQuestions.remove(questionKey);
    }
    final attempts = questions.length;
    final correctCount = correctQuestions.length;
    await _prefs.setStringList(questionsKey, questions);
    await _prefs.setStringList(correctKey, correctQuestions);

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

  /// Number of distinct questions answered in the selected grade.
  int answeredQuestionsForGrade(int grade) {
    final prefix = 'questions_${grade}_';
    return _prefs.getKeys()
        .where((key) => key.startsWith(prefix))
        .fold<int>(0, (total, key) => total + (_prefs.getStringList(key)?.length ?? 0));
  }

  /// Number of distinct questions currently marked correct in the selected grade.
  int correctAnswersForGrade(int grade) {
    final prefix = 'correct_questions_${grade}_';
    return _prefs.getKeys()
        .where((key) => key.startsWith(prefix))
        .fold<int>(0, (total, key) => total + (_prefs.getStringList(key)?.length ?? 0));
  }

  int masteredTopicsForGrade(int grade) => masteredTopics
      .where((key) => key.startsWith('${grade}_'))
      .length;

  int topicsInProgressForGrade(int grade) => _prefs.getKeys()
      .where((key) => key.startsWith('questions_${grade}_'))
      .where((key) => (_prefs.getStringList(key) ?? <String>[]).isNotEmpty)
      .length;

  /// Correct-answer rate; zero means no questions have been answered yet.
  double learningAccuracyForGrade(int grade) {
    final answered = answeredQuestionsForGrade(grade);
    if (answered == 0) return 0;
    return (correctAnswersForGrade(grade) / answered).clamp(0.0, 1.0);
  }

  List<String> get topicsDueForReview {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _prefs.getKeys()
        .where((key) => key.startsWith('review_due_'))
        .where((key) => (_prefs.getInt(key) ?? now + 1) <= now)
        .map((key) => key.substring('review_due_'.length))
        .toList();
  }

  String _ticketProgressKey(String subject, int grade, String topic) =>
      'ticket_progress_${grade}_${Uri.encodeComponent(subject)}_${Uri.encodeComponent(topic)}';

  int ticketProgress(String subject, int grade, String topic) =>
      _prefs.getInt(_ticketProgressKey(subject, grade, topic)) ?? 0;

  Future<void> setTicketProgress(String subject, int grade, String topic, int nextTask) {
    if (nextTask < 0) throw ArgumentError.value(nextTask, 'nextTask');
    return _prefs.setInt(_ticketProgressKey(subject, grade, topic), nextTask);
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

  bool _isBackupKey(String key) {
    return key == 'school_class' ||
        key == 'stars' ||
        key == 'mistakes' ||
        key == 'mastered_topics' ||
        key == 'voice_enabled' ||
        key == 'curriculum' ||
        key.startsWith('questions_') ||
        key.startsWith('correct_questions_') ||
        key.startsWith('review_due_') ||
        key.startsWith('ticket_progress_') ||
        key.startsWith('game_best_') ||
        key.startsWith('game_levels_');
  }

  Map<String, Object> _backupValues() {
    final values = <String, Object>{};
    for (final key in _prefs.getKeys()) {
      if (!_isBackupKey(key)) continue;
      final value = _prefs.get(key);
      if (value is int || value is double || value is bool || value is String) {
        values[key] = value as Object;
      } else if (value is List<String>) {
        values[key] = List<String>.from(value);
      }
    }
    return values;
  }

  /// Creates a portable JSON backup containing only Znayka learning data.
  /// Authentication tokens and unrelated plugin preferences are never exported.
  Future<String> exportBackup() async {
    final payload = <String, Object>{
      'app': 'znayka',
      'schemaVersion': backupSchemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'data': _backupValues(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Validates the whole backup before changing any saved value.
  /// Returns the number of restored preferences.
  Future<int> restoreBackup(String source) async {
    if (utf8.encode(source).length > maxBackupBytes) {
      throw const FormatException('Резервная копия слишком большая');
    }

    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic> ||
        decoded['app'] != 'znayka' ||
        decoded['schemaVersion'] != backupSchemaVersion ||
        decoded['data'] is! Map<String, dynamic>) {
      throw const FormatException('Неподдерживаемый формат резервной копии');
    }

    final rawData = decoded['data'] as Map<String, dynamic>;
    final restored = <String, Object>{};
    for (final entry in rawData.entries) {
      final key = entry.key;
      final value = entry.value;
      if (!_isBackupKey(key)) continue;

      if (key == 'school_class' &&
          (value is! int || value < 1 || value > 11)) {
        throw const FormatException('Некорректно указан класс');
      }
      if (key == 'stars' && (value is! int || value < 0)) {
        throw const FormatException('Некорректное количество звёзд');
      }
      if (value is List<dynamic>) {
        if (value.any((item) => item is! String)) {
          throw const FormatException('Некорректный список данных');
        }
        restored[key] = value.cast<String>();
      } else if (value is int || value is double || value is bool || value is String) {
        restored[key] = value;
      } else {
        throw const FormatException('Некорректное значение в резервной копии');
      }
    }

    final previous = _backupValues();
    try {
      for (final key in _prefs.getKeys().where(_isBackupKey).toList()) {
        await _prefs.remove(key);
      }
      for (final entry in restored.entries) {
        final value = entry.value;
        if (value is int) {
          await _prefs.setInt(entry.key, value);
        } else if (value is double) {
          await _prefs.setDouble(entry.key, value);
        } else if (value is bool) {
          await _prefs.setBool(entry.key, value);
        } else if (value is String) {
          await _prefs.setString(entry.key, value);
        } else if (value is List<String>) {
          await _prefs.setStringList(entry.key, value);
        }
      }
    } catch (_) {
      for (final key in _prefs.getKeys().where(_isBackupKey).toList()) {
        await _prefs.remove(key);
      }
      for (final entry in previous.entries) {
        final value = entry.value;
        if (value is int) await _prefs.setInt(entry.key, value);
        if (value is double) await _prefs.setDouble(entry.key, value);
        if (value is bool) await _prefs.setBool(entry.key, value);
        if (value is String) await _prefs.setString(entry.key, value);
        if (value is List<String>) await _prefs.setStringList(entry.key, value);
      }
      rethrow;
    }
    return restored.length;
  }
}
