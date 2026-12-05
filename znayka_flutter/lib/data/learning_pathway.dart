import 'package:flutter/material.dart';

enum LearningAgeBand { primary, middle, senior }

LearningAgeBand learningAgeBandFor(int grade) {
  if (grade <= 4) return LearningAgeBand.primary;
  if (grade <= 7) return LearningAgeBand.middle;
  return LearningAgeBand.senior;
}

String learningAgeTitle(int grade) {
  switch (learningAgeBandFor(grade)) {
    case LearningAgeBand.primary: return 'Учимся играя';
    case LearningAgeBand.middle: return 'Исследуем и открываем';
    case LearningAgeBand.senior: return 'Углублённая подготовка';
  }
}

String learningAgeDescription(int grade) {
  switch (learningAgeBandFor(grade)) {
    case LearningAgeBand.primary:
      return 'Короткие объяснения, наглядные модели, озвучка и игровые действия';
    case LearningAgeBand.middle:
      return 'Исследования, эксперименты, логика, схемы и практические задачи';
    case LearningAgeBand.senior:
      return 'Доказательства, расчёты, анализ данных и задачи повышенной сложности';
  }
}

enum LearningMode { guided, practice, assessment }

String learningModeTitle(LearningMode mode) {
  switch (mode) {
    case LearningMode.guided: return 'Обучение';
    case LearningMode.practice: return 'Тренировка';
    case LearningMode.assessment: return 'Проверка';
  }
}

enum LearningActivityKind {
  choose, match, arrange, findError, fillGap, solve, imageAnalysis, experiment, buildModel,
}

String learningActivityTitle(LearningActivityKind kind) {
  switch (kind) {
    case LearningActivityKind.choose: return 'Выбрать ответ';
    case LearningActivityKind.match: return 'Соединить пары';
    case LearningActivityKind.arrange: return 'Расставить по порядку';
    case LearningActivityKind.findError: return 'Найти ошибку';
    case LearningActivityKind.fillGap: return 'Заполнить пропуски';
    case LearningActivityKind.solve: return 'Решить самостоятельно';
    case LearningActivityKind.imageAnalysis: return 'Изучить изображение или схему';
    case LearningActivityKind.experiment: return 'Провести эксперимент';
    case LearningActivityKind.buildModel: return 'Собрать модель';
  }
}

class TicketStage {
  const TicketStage({
    required this.number,
    required this.title,
    required this.firstQuestion,
    required this.lastQuestion,
    required this.description,
  });
  final int number;
  final String title;
  final int firstQuestion;
  final int lastQuestion;
  final String description;
  int get questionCount => lastQuestion - firstQuestion + 1;
}

const int ticketQuestionCount = 20;
const List<TicketStage> ticketStages = [
  TicketStage(number: 1, title: 'Разминка', firstQuestion: 1, lastQuestion: 5, description: 'Основные знания и понятия'),
  TicketStage(number: 2, title: 'Сообразительность', firstQuestion: 6, lastQuestion: 10, description: 'Логика, закономерности и сопоставления'),
  TicketStage(number: 3, title: 'Сложные задачи', firstQuestion: 11, lastQuestion: 15, description: 'Расчёты, анализ и задачи в несколько шагов'),
  TicketStage(number: 4, title: 'Супериспытание', firstQuestion: 16, lastQuestion: 20, description: 'Задания повышенной сложности'),
];

List<List<String>> topicsByQuarter(List<String> topics) {
  if (topics.isEmpty) return const [[], [], [], []];
  return List<List<String>>.generate(4, (quarter) {
    final start = (topics.length * quarter) ~/ 4;
    final end = (topics.length * (quarter + 1)) ~/ 4;
    return topics.sublist(start, end);
  }, growable: false);
}

int quarterForTopicIndex(int index, int topicCount) {
  if (topicCount <= 0) return 1;
  for (var quarter = 0; quarter < 4; quarter++) {
    final start = (topicCount * quarter) ~/ 4;
    final end = (topicCount * (quarter + 1)) ~/ 4;
    if (index >= start && index < end) return quarter + 1;
  }
  return 4;
}

String topicProgressKey(String subject, int grade, String topic) =>
    'topic_${grade}_${Uri.encodeComponent(subject)}_${Uri.encodeComponent(topic)}';

class LearningStep {
  const LearningStep({required this.title, required this.description, required this.icon});
  final String title;
  final String description;
  final IconData icon;
}

const List<LearningStep> standardLearningSteps = [
  LearningStep(title: 'Объяснение темы', description: 'Понять новую идею на понятных примерах и иллюстрациях', icon: Icons.menu_book_rounded),
  LearningStep(title: 'Правила и формулы', description: 'Выделить главное и научиться применять правило', icon: Icons.rule_rounded),
  LearningStep(title: 'Разобранные примеры', description: 'Посмотреть решение и понять каждый шаг', icon: Icons.lightbulb_outline_rounded),
  LearningStep(title: 'Практика с подсказкой', description: 'Попробовать выполнить действие и получить поддержку', icon: Icons.extension_rounded),
  LearningStep(title: 'Самостоятельные задания', description: 'Применить знания без готового решения', icon: Icons.edit_note_rounded),
  LearningStep(title: 'Проверка знаний', description: 'Проверить понимание темы на новых заданиях', icon: Icons.fact_check_rounded),
  LearningStep(title: 'Работа над ошибками', description: 'Разобрать затруднения и вернуться к теме позже', icon: Icons.refresh_rounded),
];
