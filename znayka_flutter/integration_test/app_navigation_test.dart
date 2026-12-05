import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:znayka/main.dart' as app;

Future<void> openDrawerPage(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
  final item = find.text(label).last;
  await tester.tap(item);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android device can open every primary section and a lesson catalogue',
      (tester) async {
    await app.main();
    await tester.pumpAndSettle();

    expect(find.text('Школьные предметы'), findsOneWidget);
    expect(find.text('Математика'), findsOneWidget);

    await openDrawerPage(tester, 'Олимпиады');
    expect(find.text('Олимпиады России и Татарстана'), findsOneWidget);

    await openDrawerPage(tester, 'Игры');
    expect(find.text('Дробный Слайсер'), findsOneWidget);

    await openDrawerPage(tester, 'Работа над ошибками');
    expect(find.text('Пока нет ошибок. Так держать!'), findsOneWidget);

    await openDrawerPage(tester, 'Настройки');
    expect(find.text('Резервная копия прогресса'), findsOneWidget);

    await openDrawerPage(tester, 'Мир открытий');
    expect(find.text('Выбери приключение'), findsOneWidget);

    await openDrawerPage(tester, 'Дошкольникам');
    expect(find.text('Знайка Малыш'), findsOneWidget);

    await openDrawerPage(tester, 'Главная');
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
