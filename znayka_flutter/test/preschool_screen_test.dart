import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/screens/preschool/preschool_screen.dart';
import 'package:znayka/core/services/save_manager.dart';

void main() {
  group('PreschoolScreen', () {
    testWidgets('should open without LateInitializationError', (WidgetTester tester) async {
      // Инициализируем SaveManager перед созданием виджета
      await SaveManager.instance.init();
      
      // Создаем виджет
      await tester.pumpWidget(
        const MaterialApp(
          home: PreschoolScreen(),
        ),
      );

      // Проверяем, что экран открывается без ошибок
      expect(find.text('Знайка Малыш'), findsOneWidget);
      expect(find.text('Привет, исследователь!'), findsOneWidget);
      expect(find.text('Давай играть и узнавать новое!'), findsOneWidget);
      
      // Проверяем, что звёзды отображаются без ошибки
      expect(find.text('⭐ Звёзды: 0'), findsOneWidget);
    });

    testWidgets('should display stars correctly after initialization', (WidgetTester tester) async {
      // Инициализируем SaveManager перед созданием виджета
      await SaveManager.instance.init();
      
      await tester.pumpWidget(
        const MaterialApp(
          home: PreschoolScreen(),
        ),
      );

      // Ждем, чтобы все асинхронные операции завершились
      await tester.pumpAndSettle();

      // Проверяем, что отображается счетчик звёзд
      expect(find.byKey(const ValueKey('preschool-stars')), findsOneWidget);
    });
  });
}