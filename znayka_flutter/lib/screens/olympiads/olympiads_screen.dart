import 'package:flutter/material.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/theme/app_theme.dart';
import '../../data/school_program.dart';

class _Olympiad {
  const _Olympiad({
    required this.name,
    required this.description,
    required this.classes,
    required this.subjects,
  });

  final String name;
  final String description;
  final List<int> classes;
  final Map<String, List<int>> subjects;

  /// Предметы олимпиады строго для выбранного класса: пересечение
  /// собственной сетки олимпиады с единым словарём программы
  /// (Математика 1–6, Алгебра/Геометрия 7–11, Химия 7–11, Информатика 1–11).
  List<String> subjectsFor(int schoolClass) {
    final inProgram = SchoolProgram.subjectsForClass(schoolClass)
        .map((subject) => subject.title)
        .toSet();
    return subjects.entries
        .where((entry) => entry.value.contains(schoolClass))
        .map((entry) => entry.key)
        .expand((title) sync* {
          if (title == 'Математика' && schoolClass >= 7) {
            yield 'Алгебра';
            yield 'Геометрия';
          } else if (title == 'Английский язык') {
            if (inProgram.contains('Иностранный язык')) {
              yield 'Иностранный язык';
            }
          } else if (inProgram.contains(title) ||
              title == 'История Татарстана и татарского народа' ||
              title == 'Геология' ||
              title == 'Астрономия' ||
              title == 'Право' ||
              title == 'Экология' ||
              title == 'ОБЗР' ||
              title == 'Искусство (МХК)') {
            yield title;
          }
        })
        .toSet()
        .toList();
  }
}

const _allClasses = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
const _primaryAndMiddle = [4, 5, 6, 7, 8, 9, 10, 11];
const _middleAndHigh = [5, 6, 7, 8, 9, 10, 11];
const _tatarLanguageGrades = [4, 5, 6, 7, 8, 9, 10, 11];
const _tatarRegionalGrades = [8, 9, 10, 11];
const _senior = [7, 8, 9, 10, 11];

const _olympiads = <_Olympiad>[
  _Olympiad(
    name: 'Эверест',
    description: 'Предметная олимпиада · 10 направлений',
    classes: _allClasses,
    subjects: {
      'Математика': _allClasses,
      'Русский язык': _allClasses,
      'Химия': _senior,
      'Физика': _senior,
      'История': _middleAndHigh,
      'Информатика': _middleAndHigh,
      'Татарский язык': _allClasses,
      'Татарская литература': _allClasses,
      'Обществознание': [6, 7, 8, 9, 10, 11],
      'Геометрия': _senior,
    },
  ),
  _Olympiad(
    name: 'Всероссийская и республиканская олимпиада школьников РТ',
    description: 'Школьный и муниципальный этапы · Республика Татарстан',
    classes: _primaryAndMiddle,
    subjects: {
      'Математика': _primaryAndMiddle,
      'Русский язык': _middleAndHigh,
      'Английский язык': _middleAndHigh,
      'Астрономия': _middleAndHigh,
      'Биология': _middleAndHigh,
      'География': _middleAndHigh,
      'Геология': _tatarRegionalGrades,
      'Геометрия': _middleAndHigh,
      'Литература': _middleAndHigh,
      'Искусство (МХК)': _middleAndHigh,
      'История': _middleAndHigh,
      'История Татарстана и татарского народа': _tatarRegionalGrades,
      'ОБЗР': _middleAndHigh,
      'Обществознание': _middleAndHigh,
      'Право': _middleAndHigh,
      'Татарский язык': _tatarLanguageGrades,
      'Татарская литература': _tatarLanguageGrades,
      'Труд (технология)': _middleAndHigh,
      'Физика': _senior,
      'Физическая культура': _middleAndHigh,
      'Химия': _senior,
      'Экология': _middleAndHigh,
      'Информатика': _senior,
    },
  ),
  _Olympiad(
    name: 'РОЦ Республики Татарстан',
    description: 'Региональные предметные олимпиады',
    classes: _tatarLanguageGrades,
    subjects: {
      'Татарский язык': _tatarLanguageGrades,
      'Татарская литература': _tatarLanguageGrades,
      'История Татарстана и татарского народа': _tatarRegionalGrades,
      'Геология': _tatarRegionalGrades,
    },
  ),
  _Olympiad(
    name: 'ВсОШ — муниципальный этап',
    description: 'Заинский район · Всероссийская олимпиада школьников',
    classes: _primaryAndMiddle,
    subjects: {
      'Математика': _primaryAndMiddle,
      'Русский язык': _primaryAndMiddle,
      'Физика': _senior,
      'Химия': _senior,
      'Информатика': _senior,
    },
  ),
  _Olympiad(
    name: 'Олимпиады КФУ',
    description: 'Предметные олимпиады Казанского федерального университета',
    classes: _middleAndHigh,
    subjects: {
      'Математика': _middleAndHigh,
      'Физика': _senior,
      'Химия': _senior,
      'Биология': _middleAndHigh,
      'Информатика': _senior,
      'Русский язык': _middleAndHigh,
    },
  ),
  _Olympiad(
    name: 'Олимпиада «Иннополис»',
    description: 'Технологии, программирование и математика',
    classes: _senior,
    subjects: {
      'Информатика': _senior,
      'Математика': _senior,
    },
  ),
  _Olympiad(
    name: '«Звезда» — олимпиада КНИТУ-КАИ',
    description: 'Инженерные и естественно-научные направления',
    classes: _middleAndHigh,
    subjects: {
      'Математика': _middleAndHigh,
      'Физика': _senior,
      'Химия': _senior,
      'Русский язык': _middleAndHigh,
    },
  ),
  _Olympiad(
    name: '«Будущее химии»',
    description: 'Олимпиада «ХимТек»',
    classes: [8, 9, 10, 11],
    subjects: {
      'Химия': _senior,
    },
  ),
  _Olympiad(
    name: 'Олимпиада Эйлера',
    description: 'Математические задачи для школьников',
    classes: [7, 8],
    subjects: {
      'Математика': [7, 8],
    },
  ),
  _Olympiad(
    name: 'Олимпиада Максвелла',
    description: 'Физика для школьников 7–8 классов',
    classes: [7, 8],
    subjects: {
      'Физика': [7, 8],
    },
  ),
  _Olympiad(
    name: 'Международная олимпиада по татарскому языку',
    description: 'Язык, культура и литература татарского народа',
    classes: [8, 9, 10, 11],
    subjects: {
      'Татарский язык': [8, 9, 10, 11],
      'Татарская литература': [8, 9, 10, 11],
    },
  ),
];

class OlympiadsScreen extends StatefulWidget {
  const OlympiadsScreen({super.key, this.schoolClass = 7, this.onClassChanged});

  final int schoolClass;
  final ValueChanged<int>? onClassChanged;

  @override
  State<OlympiadsScreen> createState() => _OlympiadsScreenState();
}

class _OlympiadsScreenState extends State<OlympiadsScreen> {
  late int _schoolClass;

  @override
  void initState() {
    super.initState();
    _schoolClass = widget.schoolClass;
  }

  @override
  void didUpdateWidget(covariant OlympiadsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.schoolClass != widget.schoolClass) {
      _schoolClass = widget.schoolClass;
    }
  }

  @override
  Widget build(BuildContext context) {
    final available = _olympiads
        .where((olympiad) => olympiad.classes.contains(_schoolClass))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClayCard(
          color: const Color(0xFF287FC4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset('assets/images/3d/trophy.png',
                      width: 42,
                      height: 42,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                          Icons.emoji_events_rounded,
                          size: 42,
                          color: Colors.amber))),
              const SizedBox(height: 8),
              const Text(
                'Олимпиады России и Татарстана',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Fredoka',
                  fontFamilyFallback: AppTheme.displayFallback,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Выбери класс — увидишь только доступные олимпиады и их предметы',
                style: const TextStyle(color: Colors.white, height: 1.3),
              ),
              const SizedBox(height: 4),
              const Text(
                'Проверь свои знания и получи награды!',
                style: TextStyle(
                    color: Colors.white,
                    height: 1.3,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ClayCard(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Мой класс',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppTheme.navy),
                ),
              ),
              DropdownButton<int>(
                value: _schoolClass,
                items: [
                  for (final grade in _allClasses)
                    DropdownMenuItem(
                      value: grade,
                      child: Text('$grade класс'),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _schoolClass = value);
                    widget.onClassChanged?.call(value);
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Олимпиады для $_schoolClass класса',
          style: const TextStyle(
              fontSize: 19, fontWeight: FontWeight.w900, color: AppTheme.navy),
        ),
        const SizedBox(height: 12),
        if (available.isEmpty)
          ClayCard(
            color: AppTheme.clayBg,
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Для этого класса олимпиады пока не добавлены.',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.muted)),
              ),
            ),
          )
        else
          for (final olympiad in available)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ClayCard(
                color: Colors.white,
                onTap: null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFB52E).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color:
                                    const Color(0xFFFFB52E).withOpacity(0.4)),
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            color: Color(0xFFFFB52E),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                olympiad.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.ink,
                                    fontSize: 15),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                olympiad.description,
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.muted,
                                    fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Предметы для $_schoolClass класса',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.muted,
                            fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final subject
                            in olympiad.subjectsFor(_schoolClass))
                          ActionChip(
                            avatar: const Icon(Icons.menu_book_rounded,
                                size: 16, color: AppTheme.blue),
                            label: Text(subject,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.blue)),
                            backgroundColor: AppTheme.blue.withOpacity(0.12),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 6),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => _OlympiadPracticeScreen(
                                  olympiadName: olympiad.name,
                                  subject: subject,
                                  schoolClass: _schoolClass,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Нажми на предмет, чтобы открыть тренировку. Это учебные задания для практики, не официальные варианты олимпиады.',
                        style: TextStyle(
                            fontSize: 11, color: AppTheme.muted, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _PracticeQuestion {
  const _PracticeQuestion(
      this.text, this.options, this.answer, this.explanation);
  final String text;
  final List<String> options;
  final int answer;
  final String explanation;
}

class _OlympiadPracticeScreen extends StatefulWidget {
  const _OlympiadPracticeScreen({
    required this.olympiadName,
    required this.subject,
    required this.schoolClass,
  });

  final String olympiadName;
  final String subject;
  final int schoolClass;

  @override
  State<_OlympiadPracticeScreen> createState() =>
      _OlympiadPracticeScreenState();
}

class _OlympiadPracticeScreenState extends State<_OlympiadPracticeScreen> {
  int _index = 0;
  int? _selected;
  bool _checked = false;
  int _score = 0;
  bool _completed = false;

  static const Map<String, List<_PracticeQuestion>> _tasks = {
    'Алгебра': [
      _PracticeQuestion(
          'Найди закономерность: 2, 6, 12, 20, 30, …',
          ['36', '40', '42', '44'],
          2,
          'Разности равны 4, 6, 8, 10, затем 12. Поэтому 30 + 12 = 42.'),
      _PracticeQuestion(
          'У прямоугольника периметр 30 см, длина 9 см. Чему равна ширина?',
          ['5 см', '6 см', '7 см', '12 см'],
          1,
          '2 × (9 + ширина) = 30, значит ширина равна 6 см.'),
      _PracticeQuestion(
          'Сколько существует двузначных чисел, сумма цифр которых равна 5?',
          ['4', '5', '6', '7'],
          1,
          'Это 14, 23, 32, 41 и 50 — всего 5 чисел.'),
    ],
    'Иностранный язык': [
      _PracticeQuestion(
          'Choose the correct form: She ___ to school every day.',
          ['go', 'goes', 'going', 'gone'],
          1,
          'В Present Simple с he/she/it к глаголу обычно добавляется -s.'),
      _PracticeQuestion(
          'What is the opposite of “ancient”?',
          ['old', 'modern', 'historic', 'early'],
          1,
          'Modern означает «современный», противоположный по смыслу ancient.'),
      _PracticeQuestion(
          'Choose the correct past form of “write”.',
          ['writed', 'written', 'wrote', 'writes'],
          2,
          'Past Simple глагола write — wrote.'),
    ],
    'Математика': [
      _PracticeQuestion(
          'Найди закономерность: 2, 6, 12, 20, 30, …',
          ['36', '40', '42', '44'],
          2,
          'Разности равны 4, 6, 8, 10, затем 12. Поэтому 30 + 12 = 42.'),
      _PracticeQuestion(
          'У прямоугольника периметр 30 см, длина 9 см. Чему равна ширина?',
          ['5 см', '6 см', '7 см', '12 см'],
          1,
          '2 × (9 + ширина) = 30, значит ширина равна 6 см.'),
      _PracticeQuestion(
          'Сколько существует двузначных чисел, сумма цифр которых равна 5?',
          ['4', '5', '6', '7'],
          1,
          'Это 14, 23, 32, 41 и 50 — всего 5 чисел.'),
    ],
    'Русский язык': [
      _PracticeQuestion(
          'В каком слове пишется приставка ПРИ-?',
          ['пр..красный', 'пр..школьный', 'пр..одолеть', 'пр..кратить'],
          1,
          'Пришкольный означает находящийся рядом со школой. В словах прекрасный, преодолеть и прекратить пишется ПРЕ-. '),
      _PracticeQuestion(
          'Найди грамматическую основу: «Утром над рекой поднялся туман».',
          [
            'утром поднялся',
            'над рекой туман',
            'туман поднялся',
            'поднялся над рекой'
          ],
          2,
          'Подлежащее — туман, сказуемое — поднялся.'),
      _PracticeQuestion(
          'В каком слове все согласные звуки звонкие?',
          ['дуб', 'гора', 'зуб', 'снег'],
          1,
          'В слове «гора» согласные [г] и [р] звонкие.'),
    ],
    'Физика': [
      _PracticeQuestion(
          'Какую работу совершает сила 10 Н при перемещении тела на 3 м по направлению силы?',
          ['3 Дж', '13 Дж', '30 Дж', '300 Дж'],
          2,
          'A = F × s = 10 × 3 = 30 Дж.'),
      _PracticeQuestion(
          'Как называется явление сохранения скорости тела при отсутствии внешнего воздействия?',
          ['диффузия', 'инерция', 'конвекция', 'деформация'],
          1,
          'Инерция — явление сохранения скорости тела.'),
      _PracticeQuestion(
          'В каких единицах измеряется электрический ток?',
          ['вольт', 'ом', 'ампер', 'ватт'],
          2,
          'Силу электрического тока измеряют в амперах.'),
    ],
    'Химия': [
      _PracticeQuestion(
          'Какой заряд имеет ядро атома?',
          ['отрицательный', 'положительный', 'нулевой', 'может быть любым'],
          1,
          'Ядро содержит положительно заряженные протоны и нейтральные нейтроны.'),
      _PracticeQuestion(
          'Какова химическая формула воды?',
          ['CO₂', 'O₂', 'H₂O', 'NaCl'],
          2,
          'Молекула воды состоит из двух атомов водорода и одного атома кислорода.'),
      _PracticeQuestion(
          'Как называется переход жидкости в газ?',
          ['плавление', 'кристаллизация', 'испарение', 'конденсация'],
          2,
          'Испарение — переход вещества из жидкого состояния в газообразное.'),
    ],
    'Информатика': [
      _PracticeQuestion('Сколько бит в одном байте?', ['2', '4', '8', '16'], 2,
          'Один байт состоит из 8 бит.'),
      _PracticeQuestion(
          'Какое число в двоичной системе соответствует десятичному 5?',
          ['101', '110', '111', '100'],
          0,
          '5 = 4 + 1, поэтому двоичная запись — 101.'),
      _PracticeQuestion(
          'Что из перечисленного является устройством ввода?',
          ['монитор', 'принтер', 'клавиатура', 'колонки'],
          2,
          'Клавиатура передаёт данные от пользователя в компьютер.'),
    ],
    'Татарский язык': [
      _PracticeQuestion(
          'Выбери татарское приветствие.',
          ['Сәлам!', 'Рәхмәт!', 'Сау бул!', 'Зинһар!'],
          0,
          '«Сәлам!» — приветствие.'),
      _PracticeQuestion(
          'Что означает слово «рәхмәт»?',
          ['пожалуйста', 'спасибо', 'до свидания', 'здравствуйте'],
          1,
          '«Рәхмәт» по-татарски означает «спасибо».'),
      _PracticeQuestion(
          'Выбери правильную форму множественного числа слова «китап».',
          ['китаплар', 'китапның', 'китапка', 'китапта'],
          0,
          'Суффикс -лар образует множественное число: китаплар.'),
    ],
    'История': [
      _PracticeQuestion(
          'Как назывался древний торговый путь, связывавший Восток и Запад?',
          ['Янтарный путь', 'Шёлковый путь', 'Соляной путь', 'Путь пряностей'],
          1,
          'Великий шёлковый путь связывал регионы Азии и Европы.'),
      _PracticeQuestion(
          'В каком году произошло Крещение Руси?',
          ['862', '988', '1015', '1147'],
          1,
          'Традиционная дата Крещения Руси — 988 год.'),
      _PracticeQuestion(
          'Как назывался высший орган власти в Новгородской республике?',
          ['вече', 'дума', 'сенат', 'рада'],
          0,
          'Вече было народным собранием и высшим органом власти.'),
    ],
    'Геометрия': [
      _PracticeQuestion(
          'Сумма углов треугольника равна…',
          ['90°', '180°', '270°', '360°'],
          1,
          'Сумма внутренних углов любого евклидова треугольника равна 180°.'),
      _PracticeQuestion(
          'Как называется отрезок, соединяющий вершину треугольника с серединой противоположной стороны?',
          ['высота', 'биссектриса', 'медиана', 'перпендикуляр'],
          2,
          'Медиана соединяет вершину с серединой противоположной стороны.'),
      _PracticeQuestion(
          'Сколько диагоналей у пятиугольника?',
          ['3', '4', '5', '6'],
          2,
          'Число диагоналей n-угольника равно n(n−3)/2; для пятиугольника это 5.'),
    ],
    'Биология': [
      _PracticeQuestion(
          'Какая структура клетки содержит наследственную информацию у эукариот?',
          ['рибосома', 'ядро', 'вакуоль', 'клеточная стенка'],
          1,
          'В ядре эукариотической клетки находятся хромосомы с ДНК.'),
      _PracticeQuestion(
          'Какой газ поглощают растения при фотосинтезе?',
          ['кислород', 'азот', 'углекислый газ', 'водород'],
          2,
          'Для фотосинтеза растения используют углекислый газ и воду.'),
      _PracticeQuestion(
          'Как называется наука о грибах?',
          ['ботаника', 'микология', 'зоология', 'экология'],
          1,
          'Микология изучает грибы.'),
    ],
    'География': [
      _PracticeQuestion(
          'Какой океан самый большой по площади?',
          ['Атлантический', 'Индийский', 'Северный Ледовитый', 'Тихий'],
          3,
          'Тихий океан — крупнейший океан Земли.'),
      _PracticeQuestion(
          'Как называется линия, соединяющая точки с одинаковой высотой?',
          ['изобара', 'изотерма', 'горизонталь', 'меридиан'],
          2,
          'Горизонтали (изогипсы) показывают одинаковую абсолютную высоту.'),
      _PracticeQuestion(
          'Какой материк пересекают все меридианы?',
          ['Африка', 'Евразия', 'Антарктида', 'Австралия'],
          2,
          'Все меридианы сходятся у Северного и Южного полюсов; через Антарктиду проходят все меридианы.'),
    ],
    'Обществознание': [
      _PracticeQuestion(
          'Как называется основной закон государства?',
          ['кодекс', 'конституция', 'указ', 'договор'],
          1,
          'Конституция имеет высшую юридическую силу в государстве.'),
      _PracticeQuestion(
          'Что является признаком государства?',
          [
            'семья',
            'общая профессия',
            'территория и публичная власть',
            'одинаковые увлечения'
          ],
          2,
          'К признакам государства относятся территория, публичная власть, суверенитет и другие.'),
      _PracticeQuestion(
          'Как называется обмен товарами и услугами?',
          ['производство', 'потребление', 'торговля', 'налогообложение'],
          2,
          'Торговля — обмен товарами и услугами, обычно посредством купли-продажи.'),
    ],
    'Английский язык': [
      _PracticeQuestion(
          'Choose the correct form: She ___ to school every day.',
          ['go', 'goes', 'going', 'gone'],
          1,
          'В Present Simple с he/she/it к глаголу обычно добавляется -s.'),
      _PracticeQuestion(
          'What is the opposite of “ancient”?',
          ['old', 'modern', 'historic', 'early'],
          1,
          'Modern означает «современный», противоположный по смыслу ancient.'),
      _PracticeQuestion(
          'Choose the correct past form of “write”.',
          ['writed', 'written', 'wrote', 'writes'],
          2,
          'Past Simple глагола write — wrote.'),
    ],
  };

  List<_PracticeQuestion> get _questions =>
      _tasks[widget.subject] ??
      (widget.subject == 'Математика'
          ? (_tasks['Алгебра'] ?? const [])
          : const []);

  void _check() {
    if (_selected == null) return;
    setState(() {
      _checked = true;
      if (_selected == _questions[_index].answer) _score++;
    });
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      setState(() {
        _completed = true;
      });
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _checked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions;
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.subject,
              maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: _completed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.emoji_events_rounded,
                        size: 64, color: Color(0xFFFFB300)),
                    const SizedBox(height: 12),
                    const Text('Тренировка завершена!',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text('Правильных ответов: $_score из ${questions.length}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 18),
                    ClayButton(
                      color: AppTheme.successGreen,
                      foregroundColor: Colors.white,
                      borderRadius: 18,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                      minSize: const Size(48, 48),
                      onPressed: () => setState(() {
                        _index = 0;
                        _selected = null;
                        _checked = false;
                        _score = 0;
                        _completed = false;
                      }),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.refresh_rounded, size: 20),
                          const SizedBox(width: 8),
                          const Text('Пройти ещё раз',
                              style: TextStyle(fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClayButton(
                      color: AppTheme.clayPanel,
                      foregroundColor: AppTheme.navy,
                      borderRadius: 18,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                      minSize: const Size(48, 48),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('К списку олимпиад',
                          style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
              ),
            )
          : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFEAF5FF), Color(0xFFF8FAFF)],
                ),
              ),
              child: questions.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.construction_rounded,
                                size: 48, color: Color(0xFF1689F5)),
                            const SizedBox(height: 12),
                            Text(
                                'Тренировка по предмету «${widget.subject}» пока готовится.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 8),
                            const Text(
                                'Для этого направления задания ещё не добавлены. Мы не выдаём неподготовленные вопросы за официальные олимпиады.',
                                textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        ClayCard(
                          color: AppTheme.clayPanel,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.olympiadName,
                                    style: const TextStyle(
                                        fontSize: 13, color: Colors.black54)),
                                const SizedBox(height: 5),
                                Text(
                                    '${widget.schoolClass} класс · учебная тренировка',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF1689F5))),
                                const SizedBox(height: 12),
                                LinearProgressIndicator(
                                    value: (_index + 1) / questions.length),
                                const SizedBox(height: 7),
                                Text(
                                    'Задание ${_index + 1} из ${questions.length} · верно: $_score',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                              ]),
                        ),
                        const SizedBox(height: 14),
                        ClayCard(
                          color: AppTheme.clayPanel,
                          padding: const EdgeInsets.all(18),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(questions[_index].text,
                                    style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900)),
                                const SizedBox(height: 14),
                                for (var i = 0;
                                    i < questions[_index].options.length;
                                    i++)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: ClayButton(
                                      color: _selected == i
                                          ? const Color(0xFFDCEEFF)
                                          : Colors.white,
                                      foregroundColor: AppTheme.ink,
                                      borderRadius: 14,
                                      padding: const EdgeInsets.all(13),
                                      minSize: const Size(48, 48),
                                      onPressed: _checked
                                          ? null
                                          : () => setState(() => _selected = i),
                                      child: Row(children: [
                                        Icon(
                                            _checked &&
                                                    i ==
                                                        questions[_index].answer
                                                ? Icons.check_circle
                                                : _selected == i
                                                    ? Icons.radio_button_checked
                                                    : Icons
                                                        .radio_button_unchecked,
                                            color: _checked &&
                                                    i ==
                                                        questions[_index].answer
                                                ? Colors.green
                                                : const Color(0xFF5B779B)),
                                        const SizedBox(width: 10),
                                        Expanded(
                                            child: Text(
                                                questions[_index].options[i],
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w700))),
                                      ]),
                                    ),
                                  ),
                                if (_checked) ...[
                                  const SizedBox(height: 10),
                                  ClayCard(
                                    color: _selected == questions[_index].answer
                                        ? const Color(0xFFE5F7EB)
                                        : const Color(0xFFFFF1E5),
                                    padding: const EdgeInsets.all(13),
                                    child: Text(
                                      '${_selected == questions[_index].answer ? 'Верно!' : 'Пока неверно.'} ${questions[_index].explanation}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  child: ClayButton(
                                    color: AppTheme.blue,
                                    foregroundColor: Colors.white,
                                    borderRadius: 18,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    minSize: const Size(48, 48),
                                    onPressed: _checked
                                        ? _next
                                        : _selected == null
                                            ? null
                                            : _check,
                                    child: Text(
                                        _checked
                                            ? _index + 1 == questions.length
                                                ? 'Завершить тренировку'
                                                : 'Следующее задание'
                                            : 'Проверить ответ',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w900)),
                                  ),
                                ),
                              ]),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text(
                              'Задания составлены для тренировки и не являются официальными вариантами организаторов.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 12, color: Colors.black54)),
                        ),
                      ],
                    ),
            ),
    );
  }
}
