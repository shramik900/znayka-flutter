import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:znayka/core/services/save_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SaveManager.instance.init();
  });

  test('first completion awards one star and stores best score', () async {
    final first = await SaveManager.instance.recordGameLevelCompletion(
      gameId: 'fraction_slicer',
      level: 1,
      score: 15,
    );
    expect(first, isTrue);
    expect(SaveManager.instance.stars, 1);
    expect(SaveManager.instance.gameBestScore('fraction_slicer'), 15);
    expect(SaveManager.instance.gameCompletedLevels('fraction_slicer'), 1);
  });

  test('replaying a completed level does not award duplicate stars', () async {
    await SaveManager.instance.recordGameLevelCompletion(
      gameId: 'fraction_slicer', level: 1, score: 15,
    );
    final replay = await SaveManager.instance.recordGameLevelCompletion(
      gameId: 'fraction_slicer', level: 1, score: 20,
    );
    expect(replay, isFalse);
    expect(SaveManager.instance.stars, 1);
    expect(SaveManager.instance.gameBestScore('fraction_slicer'), 20);
  });

  test('game progress is isolated by game and level', () async {
    await SaveManager.instance.recordGameLevelCompletion(
      gameId: 'fraction_slicer', level: 2, score: 10,
    );
    await SaveManager.instance.recordGameLevelCompletion(
      gameId: 'atom_lab', level: 1, score: 8,
    );
    expect(SaveManager.instance.gameCompletedLevels('fraction_slicer'), 1);
    expect(SaveManager.instance.gameCompletedLevels('atom_lab'), 1);
    expect(SaveManager.instance.gameBestScore('fraction_slicer'), 10);
    expect(SaveManager.instance.gameBestScore('atom_lab'), 8);
    expect(SaveManager.instance.stars, 2);
  });

  test('invalid game completion data is rejected', () async {
    expect(
      () => SaveManager.instance.recordGameLevelCompletion(
        gameId: '', level: 1, score: 10,
      ),
      throwsArgumentError,
    );
    expect(
      () => SaveManager.instance.recordGameLevelCompletion(
        gameId: 'fraction_slicer', level: 0, score: 10,
      ),
      throwsArgumentError,
    );
  });
}
