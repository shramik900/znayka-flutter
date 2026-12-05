import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:znayka/main.dart' as app;

Future<void> openMenuPage(WidgetTester tester, String label) async {
  final item = find.text(label).first;
  await tester.ensureVisible(item);
  await tester.tap(item);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android landscape home opens primary sections and a lesson catalogue',
      (tester) async {
    await app.main();
    await tester.pumpAndSettle();

    expect(find.text('Школьные предметы'), findsOneWidget);
    expect(find.text('Математика'), findsWidgets);

    await openMenuPage(tester, 'Олимпиады');
    expect(find.text('Олимпиады России и Татарстана'), findsOneWidget);

    await openMenuPage(tester, 'Игры');
    expect(find.text('Дробный Слайсер'), findsOneWidget);

    await openMenuPage(tester, 'Работа над ошибками');
    expect(find.text('Пока нет ошибок. Так держать!'), findsOneWidget);

    await openMenuPage(tester, 'Настройки');
    expect(find.text('Резервная копия прогресса'), findsOneWidget);

    await openMenuPage(tester, 'Мир открытий');
    expect(find.text('Выбери приключение'), findsOneWidget);

    await openMenuPage(tester, 'Дошкольникам');
    expect(find.text('Знайка Малыш'), findsOneWidget);

    await openMenuPage(tester, 'Главная');
    expect(find.text('Школьные предметы'), findsOneWidget);

    final math = find.text('Математика').first;
    await tester.ensureVisible(math);
    await tester.tap(math);
    await tester.pumpAndSettle();
    expect(find.text('Карта учебного года'), findsOneWidget);
    expect(find.text('7 класс • учебная программа'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Школьные предметы'), findsOneWidget);
  });
}
