import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/data/lesson_materials.dart';

void main() {
  test('additional school subjects have complete authored lesson units', () {
    const samples = <({String subject, int grade, String topic})>[
      (subject: 'Русский язык', grade: 1, topic: 'Звуки и буквы'),
      (subject: 'Литература', grade: 5, topic: 'Фольклор и литературная сказка'),
      (subject: 'Обществознание', grade: 8, topic: 'Экономические системы и рынок'),
      (subject: 'Геометрия', grade: 8, topic: 'Теорема Пифагора'),
      (subject: 'Труд (технология)', grade: 8, topic: 'Робототехника и датчики'),
      (subject: 'Музыка', grade: 6, topic: 'Музыкальная культура Татарстана'),
      (subject: 'Изобразительное искусство', grade: 6, topic: 'Портрет и характер человека'),
      (subject: 'Физическая культура', grade: 8, topic: 'Функциональные возможности организма'),
    ];
    for (final sample in samples) {
      final lesson = lessonMaterialFor(sample.subject, sample.topic, sample.grade);
      expect(lesson, isNotNull, reason: '${sample.subject}: ${sample.topic}');
      expect(lesson!.introduction.trim(), isNotEmpty);
      expect(lesson.rule.trim(), isNotEmpty);
      expect(lesson.example.trim(), isNotEmpty);
      expect(lesson.practiceHint.trim(), isNotEmpty);
    }
  });
}
