/// Structured, age-aware ticket content. A ticket contains four stages of
/// five tasks; task kinds are intentionally mixed rather than repeated MCQs.
enum TicketTaskKind { choose, number, arrange, findError, match, explain }

class TicketTask {
  const TicketTask({
    required this.id,
    required this.kind,
    required this.prompt,
    required this.correctAnswer,
    required this.hint,
    required this.explanation,
    this.options = const [],
    this.pairs = const {},
  });

  final String id;
  final TicketTaskKind kind;
  final String prompt;
  final String correctAnswer;
  final String hint;
  final String explanation;
  final List<String> options;
  final Map<String, String> pairs;

  bool check(String answer) =>
      answer.trim().toLowerCase() == correctAnswer.trim().toLowerCase();

  bool checkPairs(Map<String, String> answer) =>
      pairs.length == answer.length &&
      pairs.entries.every((entry) => answer[entry.key] == entry.value);
}

class TicketStageContent {
  const TicketStageContent({
    required this.number,
    required this.title,
    required this.description,
    required this.tasks,
  });

  final int number;
  final String title;
  final String description;
  final List<TicketTask> tasks;
}

class LearningTicket {
  const LearningTicket({
    required this.subject,
    required this.grade,
    required this.topic,
    required this.stages,
  });

  final String subject;
  final int grade;
  final String topic;
  final List<TicketStageContent> stages;

  List<TicketTask> get tasks =>
      stages.expand((stage) => stage.tasks).toList(growable: false);

  bool get isComplete =>
      stages.length == 4 &&
      stages.every((stage) => stage.tasks.length == 5) &&
      tasks.length == 20 &&
      tasks.map((task) => task.id).toSet().length == 20 &&
      tasks.map((task) => task.prompt).toSet().length == 20;
}

/// First fully authored reference ticket. This is deliberately narrow:
/// unsupported topics return null instead of receiving unrelated questions.
LearningTicket? learningTicketFor(String subject, String topic, int grade) {
  if (subject != 'Математика' ||
      grade != 1 ||
      !topic.toLowerCase().contains('сложение и вычитание')) {
    return null;
  }

  const warmup = TicketStageContent(
    number: 1,
    title: 'Разминка',
    description: 'Вспоминаем числа и простые действия',
    tasks: [
      TicketTask(
        id: 'math1_add_01', kind: TicketTaskKind.choose,
        prompt: 'На полянке было 4 бабочки. Прилетели ещё 3. Сколько стало?',
        options: ['6', '7', '8', '9'], correctAnswer: '7',
        hint: 'Начни с четырёх и отсчитай ещё три шага.',
        explanation: '4 + 3 = 7. После четырёх идут пять, шесть и семь.',
      ),
      TicketTask(
        id: 'math1_add_02', kind: TicketTaskKind.number,
        prompt: 'В корзине 5 красных яблок и 2 зелёных. Сколько яблок всего?',
        correctAnswer: '7', hint: 'Сложи количество красных и зелёных яблок.',
        explanation: '5 + 2 = 7 яблок.',
      ),
      TicketTask(
        id: 'math1_add_03', kind: TicketTaskKind.arrange,
        prompt: 'Расставь числа по возрастанию: 3, 1, 4, 2.',
        options: ['3', '1', '4', '2'], correctAnswer: '1|2|3|4',
        hint: 'Сначала найди самое маленькое число.',
        explanation: 'По возрастанию числа идут так: 1, 2, 3, 4.',
      ),
      TicketTask(
        id: 'math1_add_04', kind: TicketTaskKind.findError,
        prompt: 'Миша записал: 6 − 2 = 5. Какой правильный ответ?',
        correctAnswer: '4', hint: 'Убери две единицы от шести.',
        explanation: '6 − 2 = 4. Ошибка была в результате вычитания.',
      ),
      TicketTask(
        id: 'math1_add_05', kind: TicketTaskKind.match,
        prompt: 'Соедини пример с ответом.',
        pairs: {'2 + 1': '3', '3 + 2': '5', '5 − 1': '4'},
        correctAnswer: 'pairs', hint: 'Вычисли каждый пример отдельно.',
        explanation: '2 + 1 = 3, 3 + 2 = 5, 5 − 1 = 4.',
      ),
    ],
  );

  const thinking = TicketStageContent(
    number: 2,
    title: 'Сообразительность',
    description: 'Ищем закономерности и выбираем способ решения',
    tasks: [
      TicketTask(
        id: 'math1_add_06', kind: TicketTaskKind.number,
        prompt: 'Продолжи ряд: 2, 4, 6, __.',
        correctAnswer: '8', hint: 'Каждый раз прибавляется два.',
        explanation: 'После 6 прибавляем ещё 2 и получаем 8.',
      ),
      TicketTask(
        id: 'math1_add_07', kind: TicketTaskKind.choose,
        prompt: 'Какой пример показывает, что из 9 предметов убрали 4?',
        options: ['9 + 4', '9 − 4', '4 − 9', '9 + 9'],
        correctAnswer: '9 − 4', hint: 'Когда предметов становится меньше, обычно вычитают.',
        explanation: 'Уменьшение количества записывают вычитанием: 9 − 4.',
      ),
      TicketTask(
        id: 'math1_add_08', kind: TicketTaskKind.match,
        prompt: 'Подбери к каждому числу пару, чтобы получилось 10.',
        pairs: {'1': '9', '2': '8', '3': '7'},
        correctAnswer: 'pairs', hint: 'Подумай, сколько не хватает до десяти.',
        explanation: '1 и 9, 2 и 8, 3 и 7 вместе дают 10.',
      ),
      TicketTask(
        id: 'math1_add_09', kind: TicketTaskKind.arrange,
        prompt: 'Поставь действия в порядке: сначала было 3 кубика, добавили 2, затем убрали 1.',
        options: ['Было 3', 'Добавили 2', 'Убрали 1'],
        correctAnswer: 'Было 3|Добавили 2|Убрали 1',
        hint: 'Вспомни, что происходило сначала, а что потом.',
        explanation: 'Сначала было 3 кубика, затем добавили 2, после этого убрали 1.',
      ),
      TicketTask(
        id: 'math1_add_10', kind: TicketTaskKind.explain,
        prompt: 'В равенстве 5 + □ = 8 какое число спрятано в окошке?',
        correctAnswer: '3', hint: 'От восьми отними пять.',
        explanation: '8 − 5 = 3, значит 5 + 3 = 8.',
      ),
    ],
  );

  const challenge = TicketStageContent(
    number: 3,
    title: 'Задачи исследователя',
    description: 'Применяем вычисления в новых ситуациях',
    tasks: [
      TicketTask(
        id: 'math1_add_11', kind: TicketTaskKind.findError,
        prompt: 'Проверь решение: 8 − 3 = 6. Запиши верный результат.',
        correctAnswer: '5', hint: 'Отсчитай назад три шага от восьми.',
        explanation: '8 − 3 = 5: семь, шесть, пять.',
      ),
      TicketTask(
        id: 'math1_add_12', kind: TicketTaskKind.number,
        prompt: 'У белочки было 7 орехов. Она нашла ещё 2. Сколько стало?',
        correctAnswer: '9', hint: 'К семи прибавь два.',
        explanation: '7 + 2 = 9 орехов.',
      ),
      TicketTask(
        id: 'math1_add_13', kind: TicketTaskKind.choose,
        prompt: 'Какое число больше: результат 10 − 3 или результат 2 + 4?',
        options: ['10 − 3', '2 + 4', 'Они равны', 'Нельзя узнать'],
        correctAnswer: '10 − 3', hint: 'Сначала найди оба результата.',
        explanation: '10 − 3 = 7, а 2 + 4 = 6. Семь больше шести.',
      ),
      TicketTask(
        id: 'math1_add_14', kind: TicketTaskKind.match,
        prompt: 'Найди пары примеров с одинаковым ответом.',
        pairs: {'4 + 2': '7 − 1', '3 + 3': '9 − 3', '8 − 2': '5 + 1'},
        correctAnswer: 'pairs', hint: 'Вычисли левую и правую части каждой пары.',
        explanation: 'В каждой паре оба выражения равны шести.',
      ),
      TicketTask(
        id: 'math1_add_15', kind: TicketTaskKind.number,
        prompt: 'На ветке сидели 9 птиц. 4 улетели. Сколько птиц осталось?',
        correctAnswer: '5', hint: 'Это задача на уменьшение количества.',
        explanation: '9 − 4 = 5 птиц.',
      ),
    ],
  );

  const finalStage = TicketStageContent(
    number: 4,
    title: 'Супериспытание',
    description: 'Самостоятельно решаем и объясняем',
    tasks: [
      TicketTask(
        id: 'math1_add_16', kind: TicketTaskKind.explain,
        prompt: 'В коробке 6 карандашей. Сколько нужно добавить, чтобы стало 10?',
        correctAnswer: '4', hint: 'Найди, сколько единиц от шести до десяти.',
        explanation: '10 − 6 = 4. Нужно добавить четыре карандаша.',
      ),
      TicketTask(
        id: 'math1_add_17', kind: TicketTaskKind.choose,
        prompt: 'Какое выражение решает задачу: было 5 рыбок, 2 пересадили в другой аквариум?',
        options: ['5 + 2', '5 − 2', '2 − 5', '5 + 5'],
        correctAnswer: '5 − 2', hint: 'В первом аквариуме рыбок стало меньше.',
        explanation: 'Пересадили часть рыбок, поэтому выполняем вычитание: 5 − 2 = 3.',
      ),
      TicketTask(
        id: 'math1_add_18', kind: TicketTaskKind.arrange,
        prompt: 'Расположи результаты по возрастанию: 4 + 1, 7 − 2, 3 + 3.',
        options: ['4 + 1', '7 − 2', '3 + 3'],
        correctAnswer: '4 + 1|7 − 2|3 + 3',
        hint: 'Найди каждый результат, затем сравни числа.',
        explanation: 'Один верный вариант: 4 + 1 = 5, затем 7 − 2 = 5, затем 3 + 3 = 6. Первые два результата равны пяти.',
      ),
      TicketTask(
        id: 'math1_add_19', kind: TicketTaskKind.findError,
        prompt: 'Проверь задачу: 9 конфет разделили так, что 4 съели. Осталось 6. Сколько должно остаться?',
        correctAnswer: '5', hint: 'Из девяти убрали четыре конфеты.',
        explanation: '9 − 4 = 5. Осталось пять конфет.',
      ),
      TicketTask(
        id: 'math1_add_20', kind: TicketTaskKind.number,
        prompt: 'У Лены 3 наклейки, у Оли 4, а у Саши 2. Сколько наклеек у ребят вместе?',
        correctAnswer: '9', hint: 'Сложи три количества: 3 + 4 + 2.',
        explanation: '3 + 4 = 7, затем 7 + 2 = 9 наклеек.',
      ),
    ],
  );

  return LearningTicket(
    subject: subject,
    grade: grade,
    topic: topic,
    stages: const [warmup, thinking, challenge, finalStage],
  );
}
