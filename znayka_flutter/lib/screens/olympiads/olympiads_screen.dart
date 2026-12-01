import 'package:flutter/material.dart';
import '../../core/widgets/clay_card.dart';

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

  List<String> subjectsFor(int schoolClass) => subjects.entries
      .where((entry) => entry.value.contains(schoolClass))
      .map((entry) => entry.key)
      .toList();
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
      'Химия': [8, 9, 10, 11],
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
      'Химия': [8, 9, 10, 11],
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
      'Химия': [8, 9, 10, 11],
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
      'Химия': [8, 9, 10, 11],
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
      'Химия': [8, 9, 10, 11],
      'Русский язык': _middleAndHigh,
    },
  ),
  _Olympiad(
    name: '«Будущее химии»',
    description: 'Олимпиада «ХимТек»',
    classes: [8, 9, 10, 11],
    subjects: {
      'Химия': [8, 9, 10, 11],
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
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.emoji_events_rounded, size: 42, color: Colors.amber),
              SizedBox(height: 8),
              Text(
                'Олимпиады России и Татарстана',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'Выбери класс — увидишь только доступные олимпиады и их предметы',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Мой класс',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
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
        ),
        const SizedBox(height: 8),
        Text(
          'Олимпиады для $_schoolClass класса',
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        if (available.isEmpty)
          const Center(child: Text('Для этого класса олимпиады пока не добавлены.'))
        else
          for (final olympiad in available)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                leading: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Colors.amber,
                ),
                title: Text(
                  olympiad.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(olympiad.description),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Предметы для $_schoolClass класса',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final subject in olympiad.subjectsFor(_schoolClass))
                        Chip(
                          avatar: const Icon(Icons.menu_book_rounded, size: 17),
                          label: Text(subject),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Тренировочные задания для этих направлений добавляются отдельно. Официальные варианты и даты сверяются с организаторами.',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
