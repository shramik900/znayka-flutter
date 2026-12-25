import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/main.dart';
import 'package:znayka/screens/games_screen.dart';
import 'package:znayka/screens/home_screen.dart';
import 'package:znayka/screens/lesson_screen.dart';
import 'package:znayka/screens/quiz_screen.dart';
import 'package:znayka/screens/school_screen.dart';
import 'package:znayka/screens/settings_screen.dart';
import 'package:znayka/screens/subject_screen.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/data/subjects_data.dart';

void main() {
  void configureSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('Главный экран запускается и показывает приветствие', (tester) async {
    configureSize(tester, const Size(390, 844));
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Готов к приключениям?'), findsOneWidget);
    expect(find.text('Начать обучение'), findsOneWidget);
  });

  for (final size in const [
    Size(320, 568),
    Size(360, 640),
    Size(390, 844),
    Size(430, 932),
  ]) {
    testWidgets(
        'Главная помещается в портрете ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      configureSize(tester, size);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const HomeScreen()),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Готов к приключениям?'), findsOneWidget);
      expect(find.text('Начать обучение'), findsOneWidget);
      expect(find.text('Олимпиады и соревнования'), findsOneWidget);
    });
  }

  for (final size in const [Size(640, 360), Size(844, 390), Size(932, 430)]) {
    testWidgets(
        'Главная помещается в ландшафте ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      configureSize(tester, size);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const HomeScreen()),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Готов к приключениям?'), findsOneWidget);
      expect(find.text('Начать обучение'), findsOneWidget);
      expect(find.text('Твой прогресс'), findsOneWidget);
      expect(find.text('Иван'), findsOneWidget);
    });
  }

  testWidgets('Кнопка «Начать обучение» открывает экран школы', (tester) async {
    configureSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const HomeScreen()),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Начать обучение'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SchoolScreen), findsOneWidget);
    expect(find.text('Выбери предмет и начни урок!'), findsOneWidget);
  });

  testWidgets('Боковое меню открывается и ведёт в настройки', (tester) async {
    configureSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const HomeScreen()),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('Меню'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Бонусы и награды! >'), findsOneWidget);
    await tester.tap(find.text('Настройки'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('Урок открывается и запускает викторину', (tester) async {
    configureSize(tester, const Size(390, 844));
    final subject = SubjectsData.byId('math');
    final lesson = subject.grades.first.lessons.first;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LessonScreen(subject: subject, lesson: lesson),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Тема: Дроби'), findsOneWidget);
    expect(find.text('Перейти к заданию →'), findsOneWidget);

    await tester.tap(find.text('Перейти к заданию →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(QuizScreen), findsOneWidget);
    expect(find.text('Задание 1 из 10'), findsOneWidget);
    expect(find.text('00:45'), findsOneWidget);

    await tester.tap(find.text('1'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Задание 1 из 10'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Карточки предметов на главной ведут на экран предмета',
      (tester) async {
    configureSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const HomeScreen()),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Математика').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(SubjectScreen), findsOneWidget);
  });

  testWidgets('Игры открываются и запускают мини-игру', (tester) async {
    configureSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const GamesScreen()),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Алгебра на весах'), findsOneWidget);
    await tester.tap(find.text('Алгебра на весах'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(GamePlayScreen), findsOneWidget);
  });
}
