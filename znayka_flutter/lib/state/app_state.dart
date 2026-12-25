import 'package:flutter/foundation.dart';
import 'package:znayka/core/services/save_manager.dart';
import 'package:znayka/data/subjects_data.dart';

/// Живое состояние приложения «Знайка»: баланс звёзд, прогресс, достижения,
/// профиль ученика и реплики кота-маскота. Любой экран слушает [AppState]
/// через [AnimatedBuilder] / [ListenableBuilder] и мгновенно обновляется.
class AppState extends ChangeNotifier {
  AppState._();

  static final AppState instance = AppState._();

  static const List<String> kittenPhrases = <String>[
    'Ты можешь больше!',
    'Так держать, Знайка!',
    'Ещё 1 урок до новой медали!',
    'Ты настоящий гений!',
  ];

  static const List<String> funFacts = <String>[
    'Свет от Солнца летит до Земли около 8 минут!',
    'В одном байте ровно 8 бит — как 8 ноток в октаве!',
    'У осьминога три сердца и синяя кровь!',
    'Земля — третья планета от Солнца, наш космический дом!',
    'Молния в 5 раз горячее поверхности Солнца!',
    'Число \u03C0 бесконечно: 3,1415926…',
    'В таблице Менделеева 118 химических элементов!',
    'Сердце кита бьётся всего 8–10 раз в минуту!',
  ];

  int _coins = 1280;
  double _progress = 0.78; // 78% — общий прогресс обучения
  double _starProgress = 0.85; // 85% — полоса звёзд
  int _lessonsCompleted = 12;
  int _quizzesCompleted = 0;
  int _gamesCompleted = 0;
  int _achievementsCount = 25;
  String _userName = 'Иван';
  String _userGrade = '5 класс';
  int _kittenPhraseIndex = 0;
  int _factIndex = 0;
  final Set<String> _claimedBonuses = <String>{};

  final Map<String, double> _subjectProgress = <String, double>{
    'math': 0.86,
    'russian': 0.74,
    'env': 0.92,
    'physics': 0.79,
    'chemistry': 0.66,
    'biology': 0.82,
    'history': 0.71,
    'geography': 0.88,
    'literature': 0.77,
    'informatics': 0.84,
    'tatar': 0.68,
    'tatar_literature': 0.63,
  };

  int get coins => _coins;

  Future<void> spendCoins(int amount) async {
    if (_coins >= amount) {
      _coins = (_coins - amount).clamp(0, 999999);
      await SaveManager.instance.setCoins(_coins);
      notifyListeners();
    }
  }
  double get progress => _progress;
  int get progressPercent => (_progress * 100).round().clamp(0, 100);
  double get starProgress => _starProgress;
  int get starPercent => (_starProgress * 100).round().clamp(0, 100);
  int get lessonsCompleted => _lessonsCompleted;
  int get quizzesCompleted => _quizzesCompleted;
  int get gamesCompleted => _gamesCompleted;
  int get achievementsCount => _achievementsCount;
  String get userName => _userName;
  String get userGrade => _userGrade;
  String get kittenPhrase =>
      kittenPhrases[_kittenPhraseIndex % kittenPhrases.length];
  int get kittenPhraseIndex => _kittenPhraseIndex;

  double subjectProgress(String subjectId) =>
      _subjectProgress[subjectId] ?? _progress;

  List<MapEntry<String, double>> get subjectProgressEntries {
    final result = <MapEntry<String, double>>[];
    for (final subject in SubjectsData.all) {
      result.add(MapEntry(subject.id, subjectProgress(subject.id)));
    }
    return result;
  }

  bool isBonusClaimed(String id) => _claimedBonuses.contains(id);

  void addReward({
    int coins = 0,
    double progressDelta = 0,
    double starDelta = 0,
  }) {
    if (coins != 0) _coins = (_coins + coins).clamp(0, 999999);
    if (progressDelta != 0) {
      _progress = (_progress + progressDelta).clamp(0.0, 1.0);
    }
    if (starDelta != 0) {
      _starProgress = (_starProgress + starDelta).clamp(0.0, 1.0);
    }
    notifyListeners();
  }

  /// Завершение урока или викторины: награда и рост прогресса.
  void recordQuizCompletion({
    required int correct,
    required int total,
    String? subjectId,
  }) {
    final ratio = total <= 0 ? 0.0 : (correct / total).clamp(0.0, 1.0);
    final reward = 50 + (ratio * 150).round();
    _coins += reward;
    _progress = (_progress + 0.02 + ratio * 0.05).clamp(0.0, 1.0);
    _starProgress = (_starProgress + 0.02 + ratio * 0.04).clamp(0.0, 1.0);
    _lessonsCompleted += 1;
    _quizzesCompleted += 1;
    if (subjectId != null) {
      final prev = _subjectProgress[subjectId] ?? _progress;
      _subjectProgress[subjectId] =
          (prev + 0.05 + ratio * 0.05).clamp(0.0, 1.0);
    }
    _achievementsCount = 25 + _quizzesCompleted + _gamesCompleted;
    notifyListeners();
  }

  void recordLessonCompletion({
    int coins = 50,
    double progressDelta = 0.02,
    String? subjectId,
  }) {
    _coins += coins;
    _progress = (_progress + progressDelta).clamp(0.0, 1.0);
    _starProgress = (_starProgress + progressDelta).clamp(0.0, 1.0);
    _lessonsCompleted += 1;
    if (subjectId != null) {
      final prev = _subjectProgress[subjectId] ?? _progress;
      _subjectProgress[subjectId] = (prev + 0.05).clamp(0.0, 1.0);
    }
    notifyListeners();
  }

  /// Завершение мини-игры: баланс и прогресс растут вместе с результатом.
  void recordGameCompletion({required int score, String? gameId}) {
    final bonusCoins = score > 0 ? (score ~/ 2).clamp(20, 150).toInt() : 20;
    _coins += bonusCoins;
    _progress = (_progress + 0.015).clamp(0.0, 1.0);
    _starProgress = (_starProgress + 0.015).clamp(0.0, 1.0);
    _gamesCompleted += 1;
    _achievementsCount = 25 + _quizzesCompleted + _gamesCompleted;
    if (gameId != null) {
      final prev = _subjectProgress[gameId] ?? _progress;
      _subjectProgress[gameId] = (prev + 0.03).clamp(0.0, 1.0);
    }
    notifyListeners();
  }

  /// Получение бонуса. Один и тот же бонус нельзя забрать дважды.
  bool claimBonus(String bonusId, int amount) {
    if (_claimedBonuses.contains(bonusId)) return false;
    _claimedBonuses.add(bonusId);
    _coins += amount;
    _progress = (_progress + 0.01).clamp(0.0, 1.0);
    _starProgress = (_starProgress + 0.02).clamp(0.0, 1.0);
    notifyListeners();
    return true;
  }

  void updateProfile({String? name, String? grade }) {
    final nextName = name?.trim();
    if (nextName != null && nextName.isNotEmpty) _userName = nextName;
    if (grade != null && grade.trim().isNotEmpty) _userGrade = grade.trim();
    notifyListeners();
  }

  void nextKittenPhrase() {
    _kittenPhraseIndex = (_kittenPhraseIndex + 1) % kittenPhrases.length;
    notifyListeners();
  }

  String nextFunFact() {
    _factIndex = (_factIndex + 1) % funFacts.length;
    return funFacts[_factIndex];
  }
}