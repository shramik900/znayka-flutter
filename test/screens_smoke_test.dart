import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/screens/achievements_screen.dart';
import 'package:znayka/screens/bonuses_screen.dart';
import 'package:znayka/screens/exams_screen.dart';
import 'package:znayka/screens/games_screen.dart';
import 'package:znayka/screens/help_screen.dart';
import 'package:znayka/screens/lesson_screen.dart';
import 'package:znayka/screens/olympiads_screen.dart';
import 'package:znayka/screens/profile_screen.dart';
import 'package:znayka/screens/quiz_screen.dart';
import 'package:znayka/screens/school_screen.dart';
import 'package:znayka/screens/settings_screen.dart';
import 'package:znayka/screens/subject_screen.dart';
import 'package:znayka/theme/app_theme.dart';

void main() {
  final subject = SubjectsData.byId('math');
  final lesson = subject.grades.first.lessons.first;

  final screens = <String, Widget>{
    'school': const SchoolScreen(title: 'Школа'),
    'subject': SubjectScreen(subject: subject),
    'lesson': LessonScreen(subject: subject, lesson: lesson),
    'quiz': QuizScreen(subject: subject, lesson: lesson),
    'games': const GamesScreen(),
    'profile': const ProfileScreen(),
    'olympiads': const OlympiadsScreen(),
    'exams': const ExamsScreen(),
    'achievements': const AchievementsScreen(),
    'settings': const SettingsScreen(),
    'help': const HelpScreen(),
    'bonuses': const BonusesScreen(),
  };

  for (final entry in screens.entries) {
    for (final size in const [
      Size(360, 640),
      Size(320, 568),
      Size(640, 360),
      Size(844, 390),
    ]) {
      testWidgets(
          '${entry.key} fits ${size.width.toInt()}x${size.height.toInt()}',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: entry.value),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(Scaffold), findsWidgets);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 100));
      });
    }
  }

  testWidgets('Бонусы: выбор награды и получение', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const BonusesScreen()),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Ты молодец!'), findsOneWidget);
    expect(find.text('Забрать награду'), findsOneWidget);
    await tester.tap(find.text('Забрать награду'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Награда получена!'), findsWidgets);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Достижения: открывается описание награды', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const AchievementsScreen()),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Твой прогресс'), findsOneWidget);
    expect(find.text('Награды:'), findsOneWidget);
    await tester.tap(find.text('Первые шаги'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Получено!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Помощь: переключение разделов', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const HelpScreen()),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Мы всегда рады!'), findsOneWidget);
    await tester.tap(find.text('Обратная связь'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('help@znayka.ru'), findsOneWidget);
  });

  testWidgets('Настройки: переключатель меняет состояние', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const SettingsScreen()),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Уведомления'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pump(const Duration(milliseconds: 200));
    final sw = tester.widget<Switch>(find.byType(Switch).first);
    expect(sw.value, isFalse);
  });
}
