import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:znayka/core/services/save_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SaveManager.instance.init();
  });

  test('a topic is not mastered by repeating the same question', () async {
    for (var i = 0; i < 6; i++) {
      await SaveManager.instance.recordTopicAttempt(
        subject: 'Математика',
        grade: 5,
        topic: 'Обыкновенные дроби',
        questionId: 'same-question',
        correct: true,
      );
    }
    expect(SaveManager.instance.topicAttempts('Математика', 5, 'Обыкновенные дроби'), 1);
    expect(SaveManager.instance.isTopicMastered('Математика', 5, 'Обыкновенные дроби'), isFalse);
  });

  test('five distinct questions with at least 80 percent correct master a topic', () async {
    for (var i = 0; i < 5; i++) {
      await SaveManager.instance.recordTopicAttempt(
        subject: 'Математика',
        grade: 5,
        topic: 'Обыкновенные дроби',
        questionId: 'question-$i',
        correct: i != 4,
      );
    }
    expect(SaveManager.instance.isTopicMastered('Математика', 5, 'Обыкновенные дроби'), isTrue);
  });

  test('topic mastery is isolated by class and subject', () async {
    await SaveManager.instance.recordTopicAttempt(
      subject: 'Математика', grade: 5, topic: 'Дроби',
      questionId: 'a', correct: true,
    );
    expect(SaveManager.instance.isTopicMastered('Русский язык', 5, 'Дроби'), isFalse);
    expect(SaveManager.instance.isTopicMastered('Математика', 6, 'Дроби'), isFalse);
  });
}
