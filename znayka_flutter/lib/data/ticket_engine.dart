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

LearningTicket _firstGradeRussianSoundsTicket(String topic) {
  const stages = <TicketStageContent>[
    TicketStageContent(
      number: 1,
      title: 'Слышим и различаем',
      description: 'Учимся отличать звуки от букв',
      tasks: [
        TicketTask(
          id: 'rus1_sound_01', kind: TicketTaskKind.choose,
          prompt: 'Что мы слышим и произносим?',
          options: ['Звуки', 'Буквы', 'Слова на бумаге', 'Знаки препинания'],
          correctAnswer: 'Звуки', hint: 'Прислушайся к речи.',
          explanation: 'Мы слышим и произносим звуки, а буквы видим и пишем.',
        ),
        TicketTask(
          id: 'rus1_sound_02', kind: TicketTaskKind.choose,
          prompt: 'Что помогает записать звук на письме?',
          options: ['Буква', 'Слог', 'Предложение', 'Ударение'],
          correctAnswer: 'Буква', hint: 'Это знак, который мы пишем.',
          explanation: 'Буква — письменный знак для обозначения звука.',
        ),
        TicketTask(
          id: 'rus1_sound_03', kind: TicketTaskKind.choose,
          prompt: 'Какой звук обозначает буква А в начале слова «арбуз»?',
          options: ['Гласный', 'Согласный', 'Мягкий согласный', 'Твёрдый согласный'],
          correctAnswer: 'Гласный', hint: 'Его можно долго пропеть.',
          explanation: 'Звук [а] — гласный: при его произнесении воздух проходит свободно.',
        ),
        TicketTask(
          id: 'rus1_sound_04', kind: TicketTaskKind.number,
          prompt: 'Сколько звуков в слове «мак»?',
          correctAnswer: '3', hint: 'Произнеси слово медленно: м-а-к.',
          explanation: 'В слове «мак» три звука: [м], [а], [к].',
        ),
        TicketTask(
          id: 'rus1_sound_05', kind: TicketTaskKind.match,
          prompt: 'Соедини группу звуков с подсказкой.',
          pairs: {'Гласные': 'Можно пропеть', 'Согласные': 'При произнесении есть преграда'},
          correctAnswer: 'pairs', hint: 'Попробуй протянуть каждый звук.',
          explanation: 'Гласные можно пропеть, а при произнесении согласных воздух встречает преграду.',
        ),
      ],
    ),
    TicketStageContent(
      number: 2,
      title: 'Буквы в словах',
      description: 'Находим буквы и звуки в коротких словах',
      tasks: [
        TicketTask(
          id: 'rus1_sound_06', kind: TicketTaskKind.number,
          prompt: 'Сколько гласных букв в слове «дом»?',
          correctAnswer: '1', hint: 'Найди букву, которую можно пропеть.',
          explanation: 'В слове «дом» одна гласная буква — о.',
        ),
        TicketTask(
          id: 'rus1_sound_07', kind: TicketTaskKind.choose,
          prompt: 'С какого согласного звука начинается слово «мак»?',
          options: ['[м]', '[а]', '[к]', '[о]'],
          correctAnswer: '[м]', hint: 'Послушай самый первый звук.',
          explanation: 'Слово «мак» начинается со звука [м].',
        ),
        TicketTask(
          id: 'rus1_sound_08', kind: TicketTaskKind.arrange,
          prompt: 'Расставь буквы по алфавиту: В, А, Б, Г.',
          options: ['В', 'А', 'Б', 'Г'], correctAnswer: 'А|Б|В|Г',
          hint: 'Вспомни начало русского алфавита.',
          explanation: 'Правильный порядок: А, Б, В, Г.',
        ),
        TicketTask(
          id: 'rus1_sound_09', kind: TicketTaskKind.findError,
          prompt: 'Маша сказала: «Буква — это то, что мы слышим». Что мы слышим?',
          correctAnswer: 'звук', hint: 'Буквы мы видим, а что воспринимаем ушами?',
          explanation: 'Мы слышим звук. Букву видим и пишем.',
        ),
        TicketTask(
          id: 'rus1_sound_10', kind: TicketTaskKind.match,
          prompt: 'Соедини слово с его первым звуком.',
          pairs: {'кот': '[к]', 'дом': '[д]', 'мак': '[м]'},
          correctAnswer: 'pairs', hint: 'Произнеси только начало каждого слова.',
          explanation: 'Кот начинается с [к], дом — с [д], мак — с [м].',
        ),
      ],
    ),
    TicketStageContent(
      number: 3,
      title: 'Звуковой исследователь',
      description: 'Определяем гласные и согласные',
      tasks: [
        TicketTask(
          id: 'rus1_sound_11', kind: TicketTaskKind.choose,
          prompt: 'Какие звуки можно пропеть?',
          options: ['Гласные', 'Согласные', 'Все звуки одинаково', 'Только шипящие'],
          correctAnswer: 'Гласные', hint: 'Попробуй протянуть звук [а].',
          explanation: 'Гласные звуки произносятся свободно и могут звучать протяжно.',
        ),
        TicketTask(
          id: 'rus1_sound_12', kind: TicketTaskKind.number,
          prompt: 'Сколько согласных звуков в слове «нос»?',
          correctAnswer: '2', hint: 'Назови звуки по порядку: н-о-с.',
          explanation: 'В слове «нос» два согласных звука: [н] и [с].',
        ),
        TicketTask(
          id: 'rus1_sound_13', kind: TicketTaskKind.explain,
          prompt: 'Как называется письменный знак, которым обозначают звук?',
          correctAnswer: 'буква', hint: 'Мы пишем её в тетради.',
          explanation: 'Звук на письме обозначают буквой.',
        ),
        TicketTask(
          id: 'rus1_sound_14', kind: TicketTaskKind.arrange,
          prompt: 'Собери слово «сок» из букв в правильном порядке.',
          options: ['к', 'с', 'о'], correctAnswer: 'с|о|к',
          hint: 'Первый звук — [с], последний — [к].',
          explanation: 'Слово записывается буквами с, о, к.',
        ),
        TicketTask(
          id: 'rus1_sound_15', kind: TicketTaskKind.findError,
          prompt: 'В слове «дом» первая буква — т. Назови правильную первую букву.',
          correctAnswer: 'д', hint: 'Посмотри на запись слова: д-о-м.',
          explanation: 'Слово «дом» начинается с буквы д.',
        ),
      ],
    ),
    TicketStageContent(
      number: 4,
      title: 'Финальная проверка',
      description: 'Применяем знания самостоятельно',
      tasks: [
        TicketTask(
          id: 'rus1_sound_16', kind: TicketTaskKind.match,
          prompt: 'Определи, какая это буква: гласная или согласная.',
          pairs: {'А': 'Гласная', 'М': 'Согласная', 'О': 'Гласная'},
          correctAnswer: 'pairs', hint: 'Гласные можно пропеть.',
          explanation: 'А и О — гласные буквы, М — согласная.',
        ),
        TicketTask(
          id: 'rus1_sound_17', kind: TicketTaskKind.number,
          prompt: 'Сколько букв в слове «шар»?',
          correctAnswer: '3', hint: 'Посчитай знаки в записи: ш-а-р.',
          explanation: 'В слове «шар» три буквы: ш, а, р.',
        ),
        TicketTask(
          id: 'rus1_sound_18', kind: TicketTaskKind.choose,
          prompt: 'Что мы записываем в тетради буквами?',
          options: ['Слова', 'Звуки голосом', 'Шум', 'Музыку'],
          correctAnswer: 'Слова', hint: 'Из букв составляются письменные единицы речи.',
          explanation: 'Слова записывают буквами.',
        ),
        TicketTask(
          id: 'rus1_sound_19', kind: TicketTaskKind.arrange,
          prompt: 'Расставь буквы по алфавиту: М, О, А, К.',
          options: ['М', 'О', 'А', 'К'], correctAnswer: 'А|К|М|О',
          hint: 'Найди место каждой буквы в алфавите.',
          explanation: 'По алфавиту: А, К, М, О.',
        ),
        TicketTask(
          id: 'rus1_sound_20', kind: TicketTaskKind.findError,
          prompt: 'В слове «мак» последняя буква — г. Какая буква должна быть последней?',
          correctAnswer: 'к', hint: 'Прочитай слово по буквам: м-а-к.',
          explanation: 'Последняя буква в слове «мак» — к.',
        ),
      ],
    ),
  ];

  return LearningTicket(
    subject: 'Русский язык',
    grade: 1,
    topic: topic,
    stages: stages,
  );
}

/// First fully authored reference ticket. This is deliberately narrow:
/// unsupported topics return null instead of receiving unrelated questions.
LearningTicket? learningTicketFor(String subject, String topic, int grade) {
  if (subject == 'Русский язык' &&
      grade == 1 &&
      topic.toLowerCase().contains('звуки и буквы')) {
    return _firstGradeRussianSoundsTicket(topic);
  }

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
