import 'dart:convert';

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

  test('backup restores learning progress and settings', () async {
    final saves = SaveManager.instance;
    await saves.setSchoolClass(4);
    await saves.addStars(25);
    await saves.addMistake('Проверить безударную гласную');
    await saves.setVoiceEnabled(false);
    await saves.setCurriculum('Татарская программа');
    await saves.setTicketProgress('Математика', 4, 'Доли', 9);
    await saves.recordTopicAttempt(
      subject: 'Математика',
      grade: 4,
      topic: 'Доли',
      questionId: 'q-1',
      correct: true,
    );

    final backup = await saves.exportBackup();
    await saves.setSchoolClass(2);
    await saves.addStars(5);
    await saves.addMistake('Вторая ошибка');
    await saves.setVoiceEnabled(true);
    await saves.setCurriculum('Русская программа');

    final count = await saves.restoreBackup(backup);

    expect(count, greaterThan(5));
    expect(saves.schoolClass, 4);
    expect(saves.stars, 25);
    expect(saves.mistakes, ['Проверить безударную гласную']);
    expect(saves.voiceEnabled, isFalse);
    expect(saves.curriculum, 'Татарская программа');
    expect(saves.ticketProgress('Математика', 4, 'Доли'), 9);
    expect(saves.topicAttempts('Математика', 4, 'Доли'), 1);
  });

  test('invalid backup is rejected without changing current progress', () async {
    final saves = SaveManager.instance;
    await saves.setSchoolClass(6);
    await saves.addStars(12);

    await expectLater(
      saves.restoreBackup(jsonEncode({
        'app': 'znayka',
        'schemaVersion': 1,
        'data': {'school_class': 99, 'stars': 0},
      })),
      throwsFormatException,
    );

    expect(saves.schoolClass, 6);
    expect(saves.stars, 12);
  });

  test('backup does not export unrelated preferences', () async {
    final saves = SaveManager.instance;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('third_party_auth_token', 'do-not-export');

    final backup = jsonDecode(await saves.exportBackup()) as Map<String, dynamic>;
    final data = backup['data'] as Map<String, dynamic>;

    expect(data.containsKey('third_party_auth_token'), isFalse);
  });
}
