import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:znayka/app/znayka_app.dart';
import 'package:znayka/core/services/save_manager.dart';
import 'package:znayka/data/curriculum.dart';
import 'package:znayka/data/school_program.dart';
import 'package:znayka/data/lesson_materials.dart';
import 'package:znayka/screens/exams/exams_screen.dart';
import 'package:znayka/screens/parent/parent_screen.dart';
import 'package:znayka/core/widgets/screen_time_guard.dart';
import 'package:znayka/core/widgets/wow_motion.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SaveManager.instance.init();
  });

  Future<void> tapNextPage(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.arrow_forward_ios_rounded).first);
    await tester.pumpAndSettle();
  }

  Future<void> swipeCarouselToText(WidgetTester tester, String text,
      {int maxSteps = 20}) async {
    for (var step = 0; step < maxSteps; step++) {
      if (find.text(text).evaluate().isNotEmpty) return;
      await tapNextPage(tester);
    }
  }

  test('app metadata is configured', () {
    expect(SaveManager.instance, isNotNull);
    expect(const ZnaykaApp(), isA<ZnaykaApp>());
  });

  testWidgets('home screen displays school subjects and class selector',
      (tester) async {
    await tester.pumpWidget(const ZnaykaApp());
    await tester.pump(const Duration(milliseconds: 1)); // Run zero-duration timers scheduled during the first frame.

    expect(find.text('Знайка'), findsOneWidget);
    expect(find.text('Открой свой предмет'), findsOneWidget);
    // 7 класс: вместо «Математики» — Алгебра и Геометрия (ФГОС).
    expect(find.text('Алгебра'), findsWidgets);
    expect(find.text('Математика'), findsNothing);
    expect(find.text('7 класс'), findsWidgets);
    expect(find.byType(DropdownButton<int>), findsWidgets);
    expect(SchoolProgram.subjectsForClass(7).map((e) => e.title),
        containsAll(['Алгебра', 'Геометрия', 'Химия', 'Физика']));
    expect(find.text('Накоплено звёзд'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-olympiad-banner')), findsNothing);
    expect(find.text('Олимпиады'), findsWidgets);
    expect(find.text('Открытия'), findsWidgets);
    expect(find.text('Твой рейтинг'), findsNothing);
  });

  testWidgets('subject list respects the selected school class',
      (tester) async {
    await SaveManager.instance.setSchoolClass(3);
    await tester.pumpWidget(const ZnaykaApp());
    await tester.pump(const Duration(milliseconds: 1)); // Run zero-duration timers scheduled during the first frame.

    expect(find.text('Математика'), findsOneWidget);
    expect(find.text('Русский язык'), findsOneWidget);
    expect(find.text('Физика'), findsNothing);
    expect(find.text('Химия'), findsNothing);
    expect(find.text('Геометрия'), findsNothing);
    expect(find.text('Алгебра'), findsNothing);
    expect(find.text('Информатика'), findsOneWidget);
  });

  testWidgets('math lesson shows a topic-specific explanation', (tester) async {
    await SaveManager.instance.setSchoolClass(3);
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Математика'));
    await tester.pumpAndSettle();
    // Карусель тем: листаем влево до нужной темы.
    for (var step = 0; step < 12; step++) {
      if (find.text('Доли и простые дроби').evaluate().isNotEmpty) break;
      await tapNextPage(tester);
    }
    await tester.tap(find.text('Доли и простые дроби'));
    await tester.pumpAndSettle();

    // Урок — карусель из трёх страниц; правило на второй странице.
    await tapNextPage(tester);
    expect(find.text('Правило'), findsOneWidget);
    expect(find.textContaining('Знаменатель показывает'), findsOneWidget);
    final exercises = find.byKey(const ValueKey('lesson-open-exercises'));
    expect(find.text('Перейти к упражнениям'), findsOneWidget);

    expect(exercises, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lesson-open-exercises')));
    await tester.pumpAndSettle();
    expect(find.text('Сколько будет 1/4 + 1/4?'), findsOneWidget);
    expect(
        find.text(
            'Знаменатель одинаковый: складываем числители. 1/4 + 1/4 = 2/4 = 1/2.'),
        findsNothing);
  });

  testWidgets('quiz screen shows hearts, speaker a 3D card and celebrate a win',
      (tester) async {
    await SaveManager.instance.setSchoolClass(3);
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Математика'));
    await tester.pumpAndSettle();
    for (var step = 0; step < 12; step++) {
      if (find.text('Доли и простые дроби').evaluate().isNotEmpty) break;
      await tapNextPage(tester);
    }
    await tester.tap(find.text('Доли и простые дроби'));
    await tester.pumpAndSettle();
    await tapNextPage(tester);
    await tester.tap(find.byKey(const ValueKey('lesson-open-exercises')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quiz-progress')), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-voice-button')), findsOneWidget);
    expect(find.text('❤️'), findsNWidgets(3));
    for (var i = 0; i < 4; i++) {
      final answer = find.byKey(ValueKey('quiz-answer-$i'));
      expect(answer, findsOneWidget);
      expect(tester.getSize(answer).height, 60);
    }

    final before = SaveManager.instance.stars;
    await tester.tap(find.text('1/2'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quiz-victory-screen')), findsOneWidget);
    expect(SaveManager.instance.stars, before + 1);
    expect(find.textContaining('+1 ⭐'), findsWidgets);
  });

  testWidgets('olympiads show Everest and class-specific subjects',
      (tester) async {
    await SaveManager.instance.setSchoolClass(7);
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Олимпиады').last);
    await tester.pumpAndSettle();

    expect(find.text('Олимпиады России и Татарстана'), findsOneWidget);
    expect(find.text('Эверест'), findsOneWidget);
    expect(find.text('РОЦ Республики Татарстан'), findsNothing);

    // 7 класс по ФГОС: вместо «Математики» — Алгебра и Геометрия.
    expect(find.text('Математика'), findsNothing);
    expect(find.text('Алгебра'), findsWidgets);
    expect(find.text('Русский язык'), findsWidgets);
    expect(find.text('Физика'), findsWidgets);
    expect(find.text('История'), findsWidgets);
    expect(find.text('Информатика'), findsWidgets);
    expect(find.text('Татарский язык'), findsWidgets);
    expect(find.text('Татарская литература'), findsWidgets);
    expect(find.text('Обществознание'), findsWidgets);
    expect(find.text('Геометрия'), findsWidgets);

    // Карусель олимпиад: листаем до РОЦ, затем меняем класс на 8 и 4.
    Future<void> swipeToOlympiad(String name) async {
      for (var step = 0; step < 10; step++) {
        if (find.text(name).evaluate().isNotEmpty) return;
        await tapNextPage(tester);
      }
    }

    Future<void> chooseClass(int grade) async {
      await tester.tap(find.byType(DropdownButton<int>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('$grade класс').last);
      await tester.pumpAndSettle();
    }

    await swipeToOlympiad('РОЦ Республики Татарстан');
    expect(find.text('РОЦ Республики Татарстан'), findsOneWidget);
    expect(find.text('Татарский язык'), findsOneWidget);
    expect(find.text('Татарская литература'), findsOneWidget);
    expect(find.text('История Татарстана и татарского народа'), findsNothing);
    expect(find.text('Геология'), findsNothing);

    await chooseClass(8);
    await swipeToOlympiad('РОЦ Республики Татарстан');
    expect(find.text('РОЦ Республики Татарстан'), findsOneWidget);
    expect(find.text('Татарский язык'), findsOneWidget);
    expect(find.text('История Татарстана и татарского народа'), findsOneWidget);
    expect(find.text('Геология'), findsOneWidget);

    await chooseClass(4);
    expect(find.text('Олимпиады для 4 класса'), findsOneWidget);
    expect(find.text('Олимпиада «Иннополис»'), findsNothing);
  });

  testWidgets(
      'fraction slicer arcade cuts pizza and drags a fraction to the plate',
      (tester) async {
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Игры').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ИГРАТЬ').first);
    await tester.pumpAndSettle();

    expect(find.text('Раздели пиццу на 2 равные части'), findsOneWidget);
    expect(
        find.byKey(const ValueKey('fraction-slice-surface')), findsOneWidget);
    expect(find.byKey(const ValueKey('fraction-token')), findsOneWidget);
    expect(find.text('Проверить ответ'), findsNothing);

    final pizza = find.byKey(const ValueKey('fraction-slice-surface'));
    final center = tester.getCenter(pizza);
    await tester.dragFrom(center + const Offset(-95, 0), const Offset(190, 0));
    await tester.pumpAndSettle();

    expect(find.textContaining('Перетащи долю 1/2'), findsOneWidget);
    final token = find.byKey(const ValueKey('fraction-token'));
    final plate = find.byKey(const ValueKey('fraction-plate-target'));
    final tokenCenter = tester.getCenter(token);
    final plateCenter = tester.getCenter(plate);
    await tester.dragFrom(tokenCenter, plateCenter - tokenCenter);
    await tester.pumpAndSettle();

    expect(find.text('Молодец! Ты собрал долю 1/2!'), findsOneWidget);
    expect(find.byKey(const ValueKey('fraction-next')), findsOneWidget);
  });

  testWidgets('home olympiads shortcut opens olympiads section',
      (tester) async {
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Олимпиады').last);
    await tester.pumpAndSettle();

    expect(find.text('Олимпиады России и Татарстана'), findsOneWidget);
    expect(find.text('Эверест'), findsOneWidget);
  });
  testWidgets('all five games are available from the game hub', (tester) async {
    await tester.pumpWidget(const ZnaykaApp());
    await tester.tap(find.text('Игры').last);
    await tester.pumpAndSettle();

    for (final title in [
      'Дробный Слайсер',
      'Алхимик Элементов',
      'Словесный Паркур',
      'Машина Времени',
      'Код Робота',
    ]) {
      expect(find.text(title), findsOneWidget);
      await tapNextPage(tester);
    }
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
  });

  testWidgets('element alchemist teaches atom structure with particle counters',
      (tester) async {
    await tester.pumpWidget(const ZnaykaApp());
    await tester.tap(find.text('Игры').last);
    await tester.pumpAndSettle();
    await tapNextPage(tester);
    await tester.tap(find.text('ИГРАТЬ').first);
    await tester.pumpAndSettle();

    expect(find.text('Собери атом Водород (H)'), findsOneWidget);
    expect(find.text('МОДЕЛЬ АТОМА'), findsOneWidget);
    expect(find.text('Протон'), findsOneWidget);
    expect(find.text('Нейтрон'), findsOneWidget);
    expect(find.text('Электрон'), findsOneWidget);
    expect(find.text('Проверить строение атома'), findsOneWidget);
  });

  testWidgets('word parkour builds words across levels and awards progress',
      (tester) async {
    await tester.pumpWidget(const ZnaykaApp());
    await tester.tap(find.text('Игры').last);
    await tester.pumpAndSettle();
    await tapNextPage(tester);
    await tapNextPage(tester);
    await tester.tap(find.text('ИГРАТЬ').first);
    await tester.pumpAndSettle();

    expect(find.text('Собери слово и помоги герою добежать до финиша!'),
        findsOneWidget);
    expect(find.textContaining('Домашнее животное'), findsOneWidget);
    for (final letter in ['К', 'О', 'Т']) {
      final letterButton = find.widgetWithText(Juicy3DButton, letter).first;
      await tester.tap(letterButton);
      await tester.pumpAndSettle();
    }
    expect(find.text('Дальше'), findsOneWidget);
    expect(find.textContaining('10'), findsWidgets);

    await tester.tap(find.text('Дальше'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Когда нет войны'), findsOneWidget);
    for (final letter in ['М', 'И', 'Р']) {
      await tester.tap(find.widgetWithText(Juicy3DButton, letter).first);
      await tester.pumpAndSettle();
    }
    expect(find.text('Дальше'), findsOneWidget);
  });

  testWidgets('olympiad subject opens interactive practice and checks answers',
      (tester) async {
    await tester.pumpWidget(const ZnaykaApp());
    await tester.tap(find.text('Олимпиады').last);
    await tester.pumpAndSettle();

    // В 7 классе чип «Математика» заменён на «Алгебра» (единый словарь).
    final mathChip = find.widgetWithText(Juicy3DButton, 'Алгебра').first;
    await tester.tap(mathChip, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.textContaining('учебная тренировка'), findsOneWidget);
    expect(
        find.text('Найди закономерность: 2, 6, 12, 20, 30, …'), findsOneWidget);
    await tester.tap(find.text('42'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Проверить ответ'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Верно!'), findsOneWidget);
    expect(find.textContaining('верно: 1'), findsOneWidget);
    final nextTask = find.text('Следующее задание');
    await tester.tap(nextTask);
    await tester.pumpAndSettle();
    expect(find.textContaining('периметр 30 см'), findsOneWidget);
  });

  testWidgets(
      'history olympiad practice accepts the correctly spelled veche answer',
      (tester) async {
    await tester.pumpWidget(const ZnaykaApp());
    await tester.tap(find.text('Олимпиады').last);
    await tester.pumpAndSettle();

    final historyChip = find.widgetWithText(Juicy3DButton, 'История');
    await tester.tap(historyChip.first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Шёлковый путь'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Проверить ответ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Следующее задание'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('988'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Проверить ответ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Следующее задание'));
    await tester.pumpAndSettle();

    expect(find.text('вече'), findsOneWidget);
    await tester.tap(find.text('вече'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Проверить ответ'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Верно!'), findsOneWidget);
  });

  testWidgets('biology lesson opens its own knowledge check', (tester) async {
    await SaveManager.instance.setSchoolClass(5);
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Биология'));
    await tester.pumpAndSettle();
    for (var step = 0; step < 12; step++) {
      if (find.text('Клеточное строение организмов').evaluate().isNotEmpty) {
        break;
      }
      await tapNextPage(tester);
    }
    await tester.tap(find.text('Клеточное строение организмов'));
    await tester.pumpAndSettle();

    await tapNextPage(tester);
    expect(find.text('Правило'), findsOneWidget);
    final openExercises = find.byKey(const ValueKey('lesson-open-exercises'));
    await tester.tap(openExercises);
    await tester.pumpAndSettle();

    expect(
      find.text(
          'Какая структура клетки хранит основную наследственную информацию у большинства эукариот?'),
      findsOneWidget,
    );
    expect(find.text('Ядро'), findsOneWidget);
  });

  test('expanded core subjects have topic-specific lesson materials', () {
    final samples = <(String, String, int)>[
      ('Биология', 'Клеточное строение организмов', 5),
      ('Физика', 'Движение и взаимодействие тел', 7),
      ('Химия', 'Первоначальные химические понятия', 8),
      ('История', 'Древняя Греция', 5),
      ('География', 'План местности и географическая карта', 5),
      ('Информатика', 'Основы алгоритмизации', 7),
      ('Окружающий мир', 'Природа живая и неживая', 1),
    ];

    for (final sample in samples) {
      final material = lessonMaterialFor(sample.$1, sample.$2, sample.$3);
      expect(material, isNotNull, reason: sample.$1);
      expect(material!.introduction.trim(), isNotEmpty, reason: sample.$1);
      expect(material.rule.trim(), isNotEmpty, reason: sample.$1);
      expect(material.example.trim(), isNotEmpty, reason: sample.$1);
      expect(material.practiceHint.trim(), isNotEmpty, reason: sample.$1);
    }
  });

  testWidgets('Tatar language lesson opens its matching knowledge check',
      (tester) async {
    await SaveManager.instance.setSchoolClass(1);
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Татарский язык'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Татарский алфавит и звуки'));
    await tester.pumpAndSettle();

    await tapNextPage(tester);
    expect(find.text('Правило'), findsOneWidget);
    final openExercises = find.byKey(const ValueKey('lesson-open-exercises'));
    await tester.tap(openExercises);
    await tester.pumpAndSettle();

    expect(find.text('В каком слове есть особая татарская буква Ә?'),
        findsOneWidget);
    expect(find.text('әни'), findsOneWidget);
  });

  testWidgets('Tatar literature lesson opens its matching knowledge check',
      (tester) async {
    await SaveManager.instance.setSchoolClass(1);
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Татарская литература'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Татарские народные сказки'));
    await tester.pumpAndSettle();

    await tapNextPage(tester);
    expect(find.text('Правило'), findsOneWidget);
    final openExercises = find.byKey(const ValueKey('lesson-open-exercises'));
    await tester.tap(openExercises);
    await tester.pumpAndSettle();

    expect(find.text('Что относится к устному народному творчеству?'),
        findsOneWidget);
    expect(find.text('Пословица'), findsOneWidget);
  });

  test(
      'food-chain biology topic has a clear lesson and matching knowledge check',
      () {
    final material =
        lessonMaterialFor('Биология', 'Пищевые цепи и связи в экосистеме', 5);
    expect(material, isNotNull);
    expect(material!.rule, contains('Стрелка направлена'));
    expect(material.example, contains('Трава → мышь → сова'));
    expect(topicsFor('Биология', 5),
        contains('Пищевые цепи и связи в экосистеме'));
  });

  test(
      'Tatar language and literature have authored lesson materials and topic checks',
      () {
    final samples = <(String, String, int)>[
      ('Татарский язык', 'Татарский алфавит и звуки', 1),
      ('Татарский язык', 'Гласные и согласные звуки', 1),
      ('Татарский язык', 'Слоги и ударение', 1),
      ('Татарский язык', 'Единственное и множественное число', 2),
      ('Татарский язык', 'Имя существительное', 2),
      ('Татарская литература', 'Татарские народные сказки', 1),
      ('Татарская литература', 'Загадки и пословицы', 1),
      ('Татарская литература', 'Стихи для детей', 1),
      ('Татарская литература', 'Тема и основная мысль рассказа', 5),
      ('Татарская литература', 'Образ героя и художественная деталь', 6),
    ];

    for (final sample in samples) {
      final material = lessonMaterialFor(sample.$1, sample.$2, sample.$3);
      expect(material, isNotNull, reason: '${sample.$1}: ${sample.$2}');
      expect(material!.introduction.trim(), isNotEmpty);
      expect(material.rule.trim(), isNotEmpty);
      expect(material.example.trim(), isNotEmpty);
      expect(material.practiceHint.trim(), isNotEmpty);
    }
  });

  test('curriculum grade ranges match when each subject is taught', () {
    for (var schoolClass = 5; schoolClass <= 11; schoolClass++) {
      expect(hasCurriculumFor('История', schoolClass), isTrue);
      expect(hasCurriculumFor('География', schoolClass), isTrue);
      expect(hasCurriculumFor('Биология', schoolClass), isTrue);
    }
    for (var schoolClass = 7; schoolClass <= 11; schoolClass++) {
      expect(hasCurriculumFor('Физика', schoolClass), isTrue);
      expect(hasCurriculumFor('Информатика', schoolClass), isTrue);
    }
    for (var schoolClass = 7; schoolClass <= 11; schoolClass++) {
      expect(hasCurriculumFor('Химия', schoolClass), isTrue);
    }
    for (var schoolClass = 1; schoolClass <= 4; schoolClass++) {
      expect(hasCurriculumFor('Окружающий мир', schoolClass), isTrue);
    }
    expect(hasCurriculumFor('История', 4), isFalse);
    expect(hasCurriculumFor('Физика', 6), isFalse);
    expect(hasCurriculumFor('Химия', 7), isTrue);
  });

  test('curriculum integrity validator detects no malformed authored topics',
      () {
    expect(validateCurriculum(), isEmpty);
  });

  test(
      'curriculum availability is explicit and never inferred for missing subjects',
      () {
    for (var schoolClass = 1; schoolClass <= 11; schoolClass++) {
      expect(hasCurriculumFor('Русский язык', schoolClass), isTrue);
      expect(hasCurriculumFor('Татарский язык', schoolClass), isTrue);
      expect(hasCurriculumFor('Татарская литература', schoolClass), isTrue);
      expect(hasCurriculumFor('Информатика', schoolClass), isTrue);
    }
    for (var schoolClass = 1; schoolClass <= 6; schoolClass++) {
      expect(hasCurriculumFor('Математика', schoolClass), isTrue);
      expect(hasCurriculumFor('Алгебра', schoolClass), isFalse);
      expect(hasCurriculumFor('Геометрия', schoolClass), isFalse);
    }
    for (var schoolClass = 7; schoolClass <= 11; schoolClass++) {
      expect(hasCurriculumFor('Алгебра', schoolClass), isTrue);
      expect(hasCurriculumFor('Геометрия', schoolClass), isTrue);
      expect(hasCurriculumFor('Химия', schoolClass), isTrue);
      expect(hasCurriculumFor('Математика', schoolClass), isFalse);
    }
    expect(SchoolProgram.validate(), isEmpty);
    expect(
        SchoolProgram.subjectsForClass(1).map((e) => e.title),
        containsAll([
          'Математика',
          'Русский язык',
          'Литературное чтение',
          'Окружающий мир',
          'Иностранный язык',
          'Татарский язык',
          'Татарская литература',
          'Информатика',
          'Музыка',
          'Изобразительное искусство'
        ]));
    expect(
        SchoolProgram.subjectsForClass(5).map((e) => e.title),
        containsAll([
          'Математика',
          'История',
          'География',
          'Биология',
          'Обществознание'
        ]));
    expect(SchoolProgram.subjectsForClass(5).map((e) => e.title),
        isNot(contains('Химия')));
    expect(SchoolProgram.subjectsForClass(9).map((e) => e.title),
        containsAll(['Алгебра', 'Геометрия', 'Химия', 'Физика']));
    for (var schoolClass = 7; schoolClass <= 11; schoolClass++) {
      expect(hasCurriculumFor('Физика', schoolClass), isTrue);
      expect(topicsFor('Физика', schoolClass), isNotEmpty);
    }
    for (var schoolClass = 1; schoolClass <= 6; schoolClass++) {
      expect(hasCurriculumFor('Физика', schoolClass), isFalse);
    }
    for (final subject in ['История', 'География', 'Биология', 'Информатика']) {
      expect(hasCurriculumFor(subject, 7), isTrue, reason: subject);
      expect(topicsFor(subject, 7), isNotEmpty, reason: subject);
    }
    expect(hasCurriculumFor('Химия', 8), isTrue);
    expect(topicsFor('Химия', 8), isNotEmpty);
    expect(hasCurriculumFor('Математика', 0), isFalse);
    expect(hasCurriculumFor('Математика', 12), isFalse);
    expect(topicsFor('Физика', 6), isEmpty);
  });

  test(
      'Tatar language and literature have explicit topics in every school class',
      () {
    for (var schoolClass = 1; schoolClass <= 11; schoolClass++) {
      expect(
        topicsFor('Татарский язык', schoolClass),
        isNotEmpty,
        reason: 'Татарский язык: нет тем для $schoolClass класса',
      );
      expect(
        topicsFor('Татарская литература', schoolClass),
        isNotEmpty,
        reason: 'Татарская литература: нет тем для $schoolClass класса',
      );
    }
    expect(
        topicsFor('Татарский язык', 1), contains('Татарский алфавит и звуки'));
    expect(topicsFor('Татарская литература', 11),
        contains('Литература Татарстана современного периода'));
  });

  testWidgets(
      'biology food-chain lesson lets a learner assemble and check a chain',
      (tester) async {
    await SaveManager.instance.setSchoolClass(5);
    await tester.pumpWidget(const ZnaykaApp());

    // Бесскролльный главный экран: все предметы уже видны.
    await tester.tap(find.text('Биология'));
    await tester.pumpAndSettle();
    for (var step = 0; step < 14; step++) {
      if (find
          .text('Пищевые цепи и связи в экосистеме')
          .evaluate()
          .isNotEmpty) {
        break;
      }
      await tapNextPage(tester);
    }
    await tester.tap(find.text('Пищевые цепи и связи в экосистеме'));
    await tester.pumpAndSettle();

    // Практика пищевой цепи — отдельная страница карусели урока.
    await swipeCarouselToText(tester, 'Собери пищевую цепь');
    final practice = find.byKey(const ValueKey('food-chain-practice'));
    expect(practice, findsOneWidget);
    final check = find.byKey(const ValueKey('food-chain-check'));
    expect(tester.widget<Juicy3DButton>(check).onPressed, isNull);

    for (final organism in ['Трава', 'Мышь', 'Сова']) {
      final organismButton = find.widgetWithText(Juicy3DButton, organism);
      await tester.tap(organismButton);
      await tester.pumpAndSettle();
    }
    await tester.drag(find.byKey(const ValueKey('food-chain-practice')),
        const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('food-chain-correct')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('food-chain-reset')));
    await tester.pumpAndSettle();
    expect(find.text('Звено 1'), findsOneWidget);
  });

  testWidgets(
      'preschool section is accessible and contains age-based learning games',
      (tester) async {
    await tester.pumpWidget(const ZnaykaApp());
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дошкольникам'));
    await tester.pumpAndSettle();

    expect(find.text('Знайка Малыш'), findsOneWidget);
    expect(find.byKey(const ValueKey('preschool-stars')), findsOneWidget);
    expect(find.text('3–4 года'), findsOneWidget);
    expect(find.text('4–5 лет'), findsOneWidget);
    expect(find.text('5–7 лет'), findsOneWidget);
    await tester.tap(find.text('5–7 лет'));
    await tester.pumpAndSettle();

    expect(find.text('Татарский язык'), findsOneWidget);

    final letters = find.byKey(const ValueKey('preschool-Буквы и звуки'));
    await tester.tap(letters);
    await tester.pumpAndSettle();
    expect(
        find.text('На какую букву начинается слово «Аист»?'), findsOneWidget);
    final firstAnswer = find.byKey(const ValueKey('preschool-answer-0'));
    await tester.tap(firstAnswer);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Проверить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Молодец! Верно!'), findsOneWidget);
    await tester.tap(find.text('Дальше'));
    await tester.pumpAndSettle();
    final secondAnswer = find.byKey(const ValueKey('preschool-answer-1'));
    await tester.tap(secondAnswer);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Проверить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Завершить'));
    await tester.pumpAndSettle();
    // The activity sheet may close its parent route in nested test navigation;
    // verify the reward is persisted independently of the screen's current route.
    expect(SaveManager.instance.stars, 1);
  });

  testWidgets('discovery hub offers a playable counting activity',
      (tester) async {
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Открытия').last);
    await tester.pumpAndSettle();
    expect(find.text('Мир открытий'), findsOneWidget);
    expect(find.textContaining('читать необязательно!'), findsOneWidget);

    await swipeCarouselToText(tester, 'Считай предметы');
    await tester.tap(find.text('Считай предметы'));
    await tester.pumpAndSettle();
    expect(find.text('Сколько здесь яблок?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('discovery-choice-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Проверить'));
    await tester.pumpAndSettle();
    expect(find.text('Ты молодец!'), findsOneWidget);
    expect(SaveManager.instance.stars, 1);
  });

  testWidgets('preschool offers a no-reading picture mode', (tester) async {
    await tester.pumpWidget(const ZnaykaApp());
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Дошкольникам'));
    await tester.pumpAndSettle();

    expect(find.text('2–3 года'), findsOneWidget);
    expect(find.text('Я пока не читаю'), findsOneWidget);
    await tester.tap(find.text('Я пока не читаю'));
    await tester.pumpAndSettle();
    final letters = find.byKey(const ValueKey('preschool-Буквы и звуки'));
    await tester.tap(letters);
    await tester.pumpAndSettle();
    expect(find.text('🦢'), findsOneWidget);
    expect(find.text('🐙'), findsOneWidget);
    expect(find.text('☂️'), findsOneWidget);
  });

  testWidgets('landscape phone uses two-zone adaptive layout', (tester) async {
    tester.view.physicalSize = const Size(915, 412);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(
        find.byKey(const ValueKey('figma-home-quick-access')), findsOneWidget);
    expect(find.byKey(const ValueKey('figma-home-profile')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('figma-home-achievements')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-landscape-sidebar')), findsNothing);
    // Правая зона (предметы) видна сразу, левая панель — баннер/профиль.
    expect(find.text('Открой свой предмет'), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);

    // Landscape menu is hidden until the user taps the menu control.
    await tester.tap(find.byKey(const ValueKey('landscape-open-drawer')));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    expect(find.textContaining('Выбранный класс'), findsWidgets);
    await tester.tap(find.descendant(
      of: find.byType(Drawer),
      matching: find.text('Школа'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);

    await tester.tap(find.byKey(const ValueKey('figma-home-quick-access')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quick-access-page')), findsOneWidget);
    await tester.tap(find.text('Мир открытий').last);
    await tester.pumpAndSettle();
    await swipeCarouselToText(tester, 'Считай предметы');
    expect(find.text('Считай предметы'), findsOneWidget);

    await tester.tap(find.text('Учёба').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('figma-home-profile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-achievements-page')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('portrait quick access opens its hub and routes to discovery',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
        tester
            .widget<NavigationBar>(find.byType(NavigationBar))
            .destinations
            .length,
        3);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    final quickAccess = find.text('Быстрый доступ');
    await tester.tap(quickAccess);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quick-access-page')), findsOneWidget);
    expect(find.text('Мир открытий'), findsOneWidget);

    await tester.tap(find.text('Мир открытий').last);
    await tester.pumpAndSettle();
    await swipeCarouselToText(tester, 'Считай предметы');
    expect(find.text('Считай предметы'), findsOneWidget);
  });

  testWidgets(
      'portrait profile and achievements opens from app bar and drawer card',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.tap(find.byTooltip('Профиль и достижения'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('profile-achievements-page')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('profile-summary-card')), findsOneWidget);
    expect(find.text('Достижения'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    final drawerProfile = find.byKey(const ValueKey('drawer-profile-card'));
    await tester.tap(drawerProfile);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-achievements-page')),
        findsOneWidget);
  });

  test('parent control preferences persist and enforce valid bounds', () async {
    expect(SaveManager.instance.dailyLimitMinutes, 210);
    expect(SaveManager.instance.gamesHidden, isFalse);

    await SaveManager.instance.setDailyLimitMinutes(0);
    await SaveManager.instance.setGamesHidden(true);

    expect(SaveManager.instance.dailyLimitMinutes, 30);
    expect(SaveManager.instance.gamesHidden, isTrue);

    await SaveManager.instance.setDailyLimitMinutes(2000);
    expect(SaveManager.instance.dailyLimitMinutes, 1440);
  });

  testWidgets('exams have an independent preparation screen', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ExamsScreen(schoolClass: 9)),
    );
    await tester.pump(const Duration(milliseconds: 1)); // Run zero-duration timers scheduled during the first frame.

    expect(find.byKey(const ValueKey('exams-screen')), findsOneWidget);
    expect(find.text('Подготовка к ОГЭ'), findsOneWidget);
    expect(find.text('Русский язык'), findsWidgets);
    // 9 класс: ОГЭ по Алгебре и Геометрии вместо «Математики» 1–6.
    expect(find.text('Алгебра'), findsWidgets);
    expect(find.text('Геометрия'), findsWidgets);
    expect(find.text('Математика'), findsNothing);
    expect(find.text('Олимпиады России и Татарстана'), findsNothing);
  });

  testWidgets('parent controls save hidden games setting', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ParentScreen()));

    expect(find.text('3 ч 30 мин'), findsOneWidget);
    final gamesSwitch = find.byKey(
      const ValueKey('parent-hide-games-switch'),
    );
    expect(gamesSwitch, findsOneWidget);
    await tester.tap(gamesSwitch);
    await tester.pumpAndSettle();

    expect(SaveManager.instance.gamesHidden, isTrue);
    expect(tester.widget<Switch>(gamesSwitch).value, isTrue);
  });

  testWidgets('home drawer opens exams as a separate route', (tester) async {
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    final examsItem = find.text('Экзамены').last;
    expect(examsItem, findsOneWidget);
    await tester.tap(examsItem);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('exams-screen')), findsOneWidget);
    expect(find.text('Подготовка к итоговой диагностике'), findsNothing);
    expect(find.text('Подготовка к экзаменам'), findsNothing);
  });

  testWidgets('hidden games are removed from home navigation', (tester) async {
    await SaveManager.instance.setGamesHidden(true);
    await tester.pumpWidget(const ZnaykaApp());

    expect(find.byIcon(Icons.sports_esports_outlined), findsOneWidget);
    expect(find.text('Игры'), findsOneWidget);
    await tester.tap(find.text('Игры').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-achievements-page')),
        findsOneWidget);
  });

  String usageDayKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  testWidgets('screen time guard blocks app at the saved daily limit',
      (tester) async {
    await SaveManager.instance.setDailyLimitMinutes(30);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
        'screen_time_date', usageDayKey(DateTime.now()));
    await preferences.setInt('screen_time_seconds', 30 * 60);

    await tester.pumpWidget(
      const MaterialApp(
        home: ScreenTimeGuard(
          child: Scaffold(body: Text('Учебный экран')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Дневной лимит исчерпан'), findsOneWidget);
    expect(find.textContaining('снова станет доступна'), findsOneWidget);
  });

  testWidgets('screen time guard resets usage from a previous day',
      (tester) async {
    await SaveManager.instance.setDailyLimitMinutes(30);
    final preferences = await SharedPreferences.getInstance();
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    await preferences.setString('screen_time_date', usageDayKey(yesterday));
    await preferences.setInt('screen_time_seconds', 60 * 60);

    await tester.pumpWidget(
      const MaterialApp(
        home: ScreenTimeGuard(
          child: Scaffold(body: Text('Учебный экран')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Дневной лимит исчерпан'), findsNothing);
    expect(preferences.getInt('screen_time_seconds'), 0);
    expect(
        preferences.getString('screen_time_date'), usageDayKey(DateTime.now()));
  });

  testWidgets('lowering the daily limit blocks an already-used session',
      (tester) async {
    await SaveManager.instance.setDailyLimitMinutes(60);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
        'screen_time_date', usageDayKey(DateTime.now()));
    await preferences.setInt('screen_time_seconds', 40 * 60);

    await tester.pumpWidget(
      const MaterialApp(
        home: ScreenTimeGuard(
          child: Scaffold(body: Text('Учебный экран')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Дневной лимит исчерпан'), findsNothing);

    await SaveManager.instance.setDailyLimitMinutes(30);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Дневной лимит исчерпан'), findsOneWidget);
  });
}
