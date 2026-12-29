import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/screens/games_screen.dart';
import 'package:znayka/theme/app_theme.dart';

void main() {
  void configureSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  const sizes = [
    Size(360, 640),
    Size(320, 568),
    Size(640, 360),
    Size(844, 390),
  ];

  for (final game in GamesScreen.games) {
    for (final size in sizes) {
      testWidgets(
        'Игра «${game.title}» помещается ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          configureSize(tester, size);
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              home: GamePlayScreen(game: game),
            ),
          );
          await tester.pump(const Duration(milliseconds: 350));
          expect(tester.takeException(), isNull);
          expect(find.byType(GamePlayScreen), findsOneWidget);

          // Освобождаем экран, чтобы остановить таймеры и анимации.
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        },
      );
    }
  }

  testWidgets('Химия: верное смешение реагентов засчитывается', (tester) async {
    configureSize(tester, const Size(390, 844));
    final game =
        GamesScreen.games.firstWhere((g) => g.id == 'chem_lab');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: GamePlayScreen(game: game),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('H').first);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('O').first);
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('H₂O'), findsWidgets);

    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.textContaining('Опыт 2'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Словесный конструктор: собирает слово из букв', (tester) async {
    configureSize(tester, const Size(390, 844));
    final game =
        GamesScreen.games.firstWhere((g) => g.id == 'word_abc');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: GamePlayScreen(game: game),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    for (final letter in ['К', 'О', 'Т']) {
      await tester.tap(find.text(letter).last);
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Робот-маршрут: доходит до звезды и идёт дальше',
      (tester) async {
    configureSize(tester, const Size(390, 844));
    final game =
        GamesScreen.games.firstWhere((g) => g.id == 'robot_route');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: GamePlayScreen(game: game),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Вперёд'));
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.textContaining('Маршрут 2'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Блиц: таймер идёт и ответ засчитывается', (tester) async {
    configureSize(tester, const Size(390, 844));
    final game =
        GamesScreen.games.firstWhere((g) => g.id == 'blitz_challenge');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: GamePlayScreen(game: game),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('с'), findsWidgets);

    await tester.tap(find.text('56'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Блиц 2 из 6'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
