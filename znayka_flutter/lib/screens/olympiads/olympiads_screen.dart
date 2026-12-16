import 'package:flutter/material.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/theme/app_theme.dart';
import '../../data/school_program.dart';
import '../../core/widgets/game_sx.dart';
import '../../core/widgets/graphic_assets.dart';
import '../../core/widgets/wow_motion.dart';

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

  static const _olympiadColors = <Color>[
    Color(0xFF8B5CF6),
    Color(0xFF2E7CD6),
    Color(0xFFFF9F2E),
    Color(0xFF2FBF71),
    Color(0xFFEC5FA8),
    Color(0xFF29B6C8),
  ];

  @override
  Widget build(BuildContext context) {
    final available = _olympiads
        .where((olympiad) => olympiad.classes.contains(_schoolClass))
        .toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        children: [
          const GameHeader(
            title: 'Олимпиады России и Татарстана',
            subtitle:
                'Выбери класс — увидишь только доступные олимпиады и предметы',
            color: Color(0xFF287FC4),
            asset: 'assets/pixar_fresh/subj_math.png',
            icon: Icons.emoji_events_rounded,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x18315B91),
                    blurRadius: 10,
                    offset: Offset(0, 3)),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.school_rounded,
                    color: AppTheme.blue, size: 22),
                const SizedBox(width: 9),
                const Expanded(
                  child: FitTitle(
                    'Мой класс',
                    fontSize: 17,
                    color: AppTheme.navy,
                    textAlign: TextAlign.left,
                    maxLines: 1,
                  ),
                ),
                DropdownButton<int>(
                  value: _schoolClass,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF367EC7)),
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF263746)),
                  items: [
                    for (final grade in _allClasses)
                      DropdownMenuItem(
                          value: grade, child: Text('$grade класс')),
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
          Align(
            alignment: Alignment.centerLeft,
            child: FitTitle(
              'Олимпиады для $_schoolClass класса',
              fontSize: 21,
              color: AppTheme.navy,
              textAlign: TextAlign.left,
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: available.isEmpty
                ? const GameTile(
                    color: AppTheme.clayBg,
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'Для этого класса олимпиады пока не добавлены.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.muted),
                      ),
                    ),
                  )
                : GameCarousel(
                    children: [
                      for (var oi = 0; oi < available.length; oi++)
                        _OlympiadLevelCard(
                          olympiad: available[oi],
                          schoolClass: _schoolClass,
                          color: _olympiadColors[oi % _olympiadColors.length],
                          stars: (oi % 3) + 1,
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Проверь свои знания и получи награды!',
            style: TextStyle(
                color: AppTheme.muted,
                fontWeight: FontWeight.w700,
                fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _OlympiadLevelCard extends StatelessWidget {
  const _OlympiadLevelCard({
    required this.olympiad,
    required this.schoolClass,
    required this.color,
    required this.stars,
  });

  final _Olympiad olympiad;
  final int schoolClass;
  final Color color;
  final int stars;

  @override
  Widget build(BuildContext context) {
    final subjects = olympiad.subjectsFor(schoolClass);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 430;
        return GameTile(
          color: color,
          padding: EdgeInsets.all(compact ? 12 : 16),
          child: FittedBox(
            fit: BoxFit.contain,
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 560,
              height: 470,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: compact ? 44 : 54,
                        height: compact ? 44 : 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .22),
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: .75),
                              width: 1.6),
                        ),
                        child: const Icon(Icons.workspace_premium_rounded,
                            color: Colors.white, size: 29),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FitTitle(olympiad.name,
                                fontSize: compact ? 19 : 23,
                                textAlign: TextAlign.left),
                            const SizedBox(height: 4),
                            Text(
                              olympiad.description,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: .92),
                                  fontSize: compact ? 12 : 13,
                                  fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const GameStars(filled: 3, fontSize: 22),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FitTitle(
                      'Предметы для $schoolClass класса',
                      fontSize: 15,
                      textAlign: TextAlign.left,
                      maxLines: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: 560,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final subject in subjects)
                              Juicy3DButton(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => _OlympiadPracticeScreen(
                                      olympiadName: olympiad.name,
                                      subject: subject,
                                      schoolClass: schoolClass,
                                    ),
                                  ),
                                ),
                                color: const Color(0xFFEAF4FF),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 8),
                                borderRadius: 14,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    (subjectAssetPath(subject) == null)
                                        ? const Icon(Icons.menu_book_rounded,
                                            size: 16, color: AppTheme.blue)
                                        : ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: GraphicImage(
                                              subjectAssetPath(subject)!,
                                              width: 24,
                                              height: 24,
                                              fallbackIcon:
                                                  Icons.menu_book_rounded,
                                              fallbackColor: AppTheme.blue,
                                            ),
                                          ),
                                    const SizedBox(width: 6),
                                    Text(
                                      subject,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.blue),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Нажми на предмет, чтобы открыть тренировку. Это учебные задания для практики, не официальные варианты олимпиады.',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        height: 1.3,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
      backgroundColor: Colors.transparent,
      appBar: AppBar(
          title: Text(widget.subject,
              maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: SkyBackground(
          child: _completed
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
                        Text(
                            'Правильных ответов: $_score из ${questions.length}',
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
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.refresh_rounded, size: 20),
                              SizedBox(width: 8),
                              Text('Пройти ещё раз',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w900)),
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
              : questions.isEmpty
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
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ClayCard(
                            color: AppTheme.clayPanel,
                            padding: const EdgeInsets.all(14),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(widget.olympiadName,
                                      style: const TextStyle(
                                          fontSize: 13, color: Colors.black54)),
                                  const SizedBox(height: 4),
                                  Text(
                                      '${widget.schoolClass} класс · учебная тренировка',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF1689F5))),
                                  const SizedBox(height: 9),
                                  LinearProgressIndicator(
                                      value: (_index + 1) / questions.length),
                                  const SizedBox(height: 6),
                                  Text(
                                      'Задание ${_index + 1} из ${questions.length} · верно: $_score',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                ]),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.topCenter,
                              child: SizedBox(
                                width: 620,
                                child: ClayCard(
                                  color: AppTheme.clayPanel,
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(questions[_index].text,
                                            style: const TextStyle(
                                                fontSize: 19,
                                                height: 1.25,
                                                fontWeight: FontWeight.w900)),
                                        const SizedBox(height: 13),
                                        for (var i = 0;
                                            i <
                                                questions[_index]
                                                    .options
                                                    .length;
                                            i++)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: ClayButton(
                                              color: _selected == i
                                                  ? const Color(0xFFDCEEFF)
                                                  : Colors.white,
                                              foregroundColor: AppTheme.ink,
                                              borderRadius: 14,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 13,
                                                      vertical: 11),
                                              minSize: const Size(48, 48),
                                              onPressed: _checked
                                                  ? null
                                                  : () => setState(
                                                      () => _selected = i),
                                              child: Row(children: [
                                                Icon(
                                                    _checked &&
                                                            i ==
                                                                questions[
                                                                        _index]
                                                                    .answer
                                                        ? Icons.check_circle
                                                        : _selected == i
                                                            ? Icons
                                                                .radio_button_checked
                                                            : Icons
                                                                .radio_button_unchecked,
                                                    color: _checked &&
                                                            i ==
                                                                questions[
                                                                        _index]
                                                                    .answer
                                                        ? Colors.green
                                                        : const Color(
                                                            0xFF5B779B)),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                    child: Text(
                                                        questions[_index]
                                                            .options[i],
                                                        style: const TextStyle(
                                                            fontWeight:
                                                                FontWeight
                                                                    .w700))),
                                              ]),
                                            ),
                                          ),
                                        if (_checked) ...[
                                          const SizedBox(height: 8),
                                          ClayCard(
                                            color: _selected ==
                                                    questions[_index].answer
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
                                      ]),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ClayButton(
                              color: AppTheme.blue,
                              foregroundColor: Colors.white,
                              borderRadius: 18,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              minSize: const Size(48, 52),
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
                          const Padding(
                            padding: EdgeInsets.only(top: 7),
                            child: Text(
                                'Задания составлены для тренировки и не являются официальными вариантами организаторов.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 11, color: Colors.black54)),
                          ),
                        ],
                      ),
                    )),
    );
  }
}
