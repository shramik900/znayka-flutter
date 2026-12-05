import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:znayka/core/services/save_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await SaveManager.instance.init();
  });

  test('ticket position is saved and isolated by subject, grade and topic', () async {
    final saves = SaveManager.instance;

    expect(saves.ticketProgress('Математика', 1, 'Счёт до 10'), 0);

    await saves.setTicketProgress('Математика', 1, 'Счёт до 10', 7);
    await saves.setTicketProgress('Русский язык', 1, 'Счёт до 10', 3);
    await saves.setTicketProgress('Математика', 2, 'Счёт до 10', 5);

    expect(saves.ticketProgress('Математика', 1, 'Счёт до 10'), 7);
    expect(saves.ticketProgress('Русский язык', 1, 'Счёт до 10'), 3);
    expect(saves.ticketProgress('Математика', 2, 'Счёт до 10'), 5);
  });

  test('mastery counts distinct questions and requires at least 80 percent', () async {
    final saves = SaveManager.instance;

    for (var i = 0; i < 4; i++) {
      await saves.recordTopicAttempt(
        subject: 'Математика',
        grade: 1,
        topic: 'Сложение',
        questionId: 'question_$i',
        correct: true,
      );
    }
    await saves.recordTopicAttempt(
      subject: 'Математика',
      grade: 1,
      topic: 'Сложение',
      questionId: 'question_4',
      correct: false,
    );

    expect(saves.topicAttempts('Математика', 1, 'Сложение'), 5);
    expect(saves.isTopicMastered('Математика', 1, 'Сложение'), isTrue);

    await saves.recordTopicAttempt(
      subject: 'Математика',
      grade: 1,
      topic: 'Сложение',
      questionId: 'question_3',
      correct: false,
    );

    expect(saves.topicAttempts('Математика', 1, 'Сложение'), 5);
    expect(saves.isTopicMastered('Математика', 1, 'Сложение'), isFalse);
  });

  test('a repeated question cannot inflate the mastery counter', () async {
    final saves = SaveManager.instance;

    for (var i = 0; i < 4; i++) {
      await saves.recordTopicAttempt(
        subject: 'Русский язык',
        grade: 2,
        topic: 'Гласные',
        questionId: 'unique_$i',
        correct: true,
      );
    }
    for (var i = 0; i < 8; i++) {
      await saves.recordTopicAttempt(
        subject: 'Русский язык',
        grade: 2,
        topic: 'Гласные',
        questionId: 'unique_0',
        correct: true,
      );
    }

    expect(saves.topicAttempts('Русский язык', 2, 'Гласные'), 4);
    expect(saves.isTopicMastered('Русский язык', 2, 'Гласные'), isFalse);
  });
}
