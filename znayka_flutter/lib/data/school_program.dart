import 'package:flutter/material.dart';
import '../models/subject.dart';

/// Единый словарь школьной программы (ФГОС + региональный компонент
/// Республики Татарстан) — единственный источник правды о том, какие
/// предметы изучаются в каждом классе (1–11).
///
/// Границы классов по требованию:
/// - 1–4: Математика, Русский язык, Литературное чтение, Окружающий мир,
///   Иностранный язык, Татарский язык, Татарская литература,
///   Информатика, Музыка / ИЗО.
/// - 5–6: Математика, Русский язык, Литература, История, География,
///   Биология, Информатика, Иностранный язык, Татарский язык,
///   Татарская литература, Обществознание.
/// - 7–9 и 10–11: Алгебра, Геометрия, Русский язык, Литература, Физика,
///   Химия, Биология, История, География, Информатика, Обществознание,
///   Иностранный язык, Татарский язык, Татарская литература.
///
/// Выбор класса (профиль / боковое меню / выпадающий список) мгновенно
/// обновляет карточки предметов, задания и олимпиады: везде используется
/// только [subjectsForClass] и [SchoolProgram].
class SchoolProgram {
  SchoolProgram._();

  static const int minClass = 1;
  static const int maxClass = 11;

  /// Ступени обучения для фильтров «1–4 / 5–9 / 10–11 классы».
  static const List<({String label, int min, int max})> stages = [
    (label: '1–4 классы', min: 1, max: 4),
    (label: '5–9 классы', min: 5, max: 9),
    (label: '10–11 классы', min: 10, max: 11),
  ];

  static bool isValidClass(int schoolClass) =>
      schoolClass >= minClass && schoolClass <= maxClass;

  static int clampClass(int schoolClass) =>
      schoolClass.clamp(minClass, maxClass);

  /// Группа (ступень), к которой относится класс.
  static int stageOf(int schoolClass) {
    final c = clampClass(schoolClass);
    if (c <= 4) return 0;
    if (c <= 9) return 1;
    return 2;
  }

  static String stageLabelOf(int schoolClass) =>
      stages[stageOf(schoolClass)].label;

  /// Предметы выбранного класса в порядке программы.
  static List<Subject> subjectsForClass(int schoolClass) =>
      subjects.where((s) => s.isAvailableFor(clampClass(schoolClass))).toList();

  static bool hasSubject(String title, int schoolClass) =>
      subjectsForClass(schoolClass).any((s) => s.title == title);

  /// Проверка словаря: каждый предмет программы имеет диапазон,
  /// 3D-ассет и не выходит за 1–11 классы. Возвращает список проблем.
  static List<String> validate() {
    final issues = <String>[];
    final seen = <String>{};
    for (final subject in subjects) {
      if (!seen.add(subject.title)) {
        issues.add('Дубль предмета: ${subject.title}');
      }
      if (subject.minClass < minClass || subject.maxClass > maxClass) {
        issues.add('${subject.title}: диапазон вне 1–11');
      }
      if (subject.minClass > subject.maxClass) {
        issues.add('${subject.title}: minClass > maxClass');
      }
      if (subject.assetPath == null || subject.assetPath!.isEmpty) {
        issues.add('${subject.title}: нет 3D-ассета');
      }
    }
    for (var c = minClass; c <= maxClass; c++) {
      if (subjectsForClass(c).isEmpty) {
        issues.add('Класс $c: нет предметов');
      }
    }
    return List.unmodifiable(issues);
  }
}

/// Словарь предметов школьной программы.
/// [Subject.assetPath] — прозрачная 3D-иконка в едином стиле макета.
const subjects = <Subject>[
  // --- 1–4 классы (и далее по ступеням) ---
  Subject('Математика', Icons.functions_rounded, Color(0xFF5799F5),
      'Числа, дроби и задачи',
      minClass: 1, maxClass: 6, assetPath: 'assets/images/3d/subj_math.png'),
  Subject('Русский язык', Icons.menu_book_rounded, Color(0xFFFF827B),
      'Грамматика и речь',
      assetPath: 'assets/images/3d/subj_russian.png'),
  Subject('Литературное чтение', Icons.auto_stories_rounded, Color(0xFFBA83D8),
      'Читаем и обсуждаем произведения',
      maxClass: 4, assetPath: 'assets/images/3d/subj_reading.png'),
  Subject('Литература', Icons.book_rounded, Color(0xFFBA83D8),
      'Произведения и анализ текста',
      minClass: 5, assetPath: 'assets/images/3d/subj_literature.png'),
  Subject('Окружающий мир', Icons.nature_people_rounded, Color(0xFF62B987),
      'Природа, человек и общество',
      maxClass: 4, assetPath: 'assets/images/3d/subj_nature.png'),
  Subject('Иностранный язык', Icons.language_rounded, Color(0xFF4AAFC4),
      'Английский и другие языки',
      minClass: 1, assetPath: 'assets/images/3d/subj_foreign.png'),
  Subject('Татарский язык', Icons.translate_rounded, Color(0xFF55B78B),
      'Тел һәм грамматика',
      assetPath: 'assets/images/3d/subj_tatar_lang.png'),
  Subject('Татарская литература', Icons.auto_stories_rounded, Color(0xFFE69A55),
      'Әдәбият һәм уку',
      assetPath: 'assets/images/3d/subj_tatar_lit.png'),
  Subject('Информатика', Icons.computer_rounded, Color(0xFF42B7C8),
      'Алгоритмы и код',
      minClass: 1, assetPath: 'assets/images/3d/subj_informatics.png'),
  Subject('Музыка', Icons.music_note_rounded, Color(0xFFDA8AB0),
      'Музыкальные произведения и ритм',
      maxClass: 4, assetPath: 'assets/images/3d/subj_music.png'),
  Subject('Изобразительное искусство', Icons.palette_rounded, Color(0xFFE5A45E),
      'Рисование, композиция и искусство',
      maxClass: 4, assetPath: 'assets/images/3d/subj_art.png'),
  Subject('Физическая культура', Icons.sports_handball_rounded,
      Color(0xFF61A7C9), 'Движение, упражнения и здоровье',
      assetPath: 'assets/images/3d/subj_pe.png'),
  Subject('Труд (технология)', Icons.build_rounded, Color(0xFFB88B62),
      'Технологии, материалы и практические навыки',
      assetPath: 'assets/images/3d/subj_tech.png'),
  // --- 5–6 классы ---
  Subject('История', Icons.account_balance_rounded, Color(0xFFE9AC4C),
      'События и эпохи',
      minClass: 5, assetPath: 'assets/images/3d/subj_history.png'),
  Subject('География', Icons.public_rounded, Color(0xFF54A8A0),
      'Страны, материки и природа',
      minClass: 5, assetPath: 'assets/images/3d/subj_geography.png'),
  Subject('Биология', Icons.eco_rounded, Color(0xFF70AE65), 'Живая природа',
      minClass: 5, assetPath: 'assets/images/3d/subj_biology.png'),
  Subject('Обществознание', Icons.public_rounded, Color(0xFF777FD5),
      'Общество и человек',
      minClass: 5, assetPath: 'assets/images/3d/subj_society.png'),
  // --- 7–11 классы ---
  Subject('Алгебра', Icons.functions_rounded, Color(0xFF7C6CF0),
      'Уравнения, функции и графики',
      minClass: 7, assetPath: 'assets/images/3d/subj_algebra.png'),
  Subject('Геометрия', Icons.change_history_rounded, Color(0xFF57B8D9),
      'Фигуры, углы и измерения',
      minClass: 7, assetPath: 'assets/images/3d/subj_geometry.png'),
  Subject('Физика', Icons.bolt_rounded, Color(0xFF9B83E8), 'Законы природы',
      minClass: 7, assetPath: 'assets/images/3d/subj_physics.png'),
  Subject(
      'Химия', Icons.science_rounded, Color(0xFF43BFA0), 'Вещества и реакции',
      minClass: 7, assetPath: 'assets/images/3d/subj_chemistry.png'),
];
