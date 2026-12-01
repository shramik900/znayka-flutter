import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:znayka/app/znayka_app.dart';
import 'package:znayka/core/services/save_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SaveManager.instance.init();
  });

  test('app metadata is configured', () {
    expect(SaveManager.instance, isNotNull);
    expect(const ZnaykaApp(), isA<ZnaykaApp>());
  });

  testWidgets('home screen displays school subjects and class selector', (tester) async {
    await tester.pumpWidget(const ZnaykaApp());

    expect(find.text('ШКОЛА'), findsOneWidget);
    expect(find.text('Школьные предметы'), findsOneWidget);
    expect(find.text('Математика'), findsOneWidget);
    expect(find.text('7 класс'), findsOneWidget);
  });

  testWidgets('subject list respects the selected school class', (tester) async {
    await SaveManager.instance.setSchoolClass(3);
    await tester.pumpWidget(const ZnaykaApp());

    expect(find.text('Математика'), findsOneWidget);
    expect(find.text('Русский язык'), findsOneWidget);
    expect(find.text('Физика'), findsNothing);
    expect(find.text('Химия'), findsNothing);
    expect(find.text('Геометрия'), findsNothing);
  });

  testWidgets('math lesson shows a topic-specific explanation', (tester) async {
    await SaveManager.instance.setSchoolClass(3);
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Математика'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Доли и простые дроби'));
    await tester.pumpAndSettle();

    expect(find.text('Правило'), findsOneWidget);
    expect(find.textContaining('Знаменатель показывает'), findsOneWidget);
    expect(find.text('Перейти к упражнениям'), findsOneWidget);

    await tester.ensureVisible(find.text('Перейти к упражнениям'));
    await tester.tap(find.text('Перейти к упражнениям'));
    await tester.pumpAndSettle();
    expect(find.text('Сколько будет 1/4 + 1/4?'), findsOneWidget);
    expect(find.text('Знаменатель одинаковый: складываем числители. 1/4 + 1/4 = 2/4 = 1/2.'), findsNothing);
  });

  testWidgets('Everest opens mixed environment and logic practice', (tester) async {
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Олимпиады').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Эверест').last);
    await tester.pumpAndSettle();

    expect(find.text('Эверест · окружающий мир'), findsOneWidget);
    expect(find.text('Вопрос 1 из 6'), findsOneWidget);
    expect(find.text('Проверить ответ'), findsOneWidget);

    await tester.tap(find.text('1 класс'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('4 класс').last);
    await tester.pumpAndSettle();
    expect(find.text('4 класс'), findsOneWidget);
    expect(find.text('Вопрос 1 из 6'), findsOneWidget);
  });

  testWidgets('bottom navigation opens olympiads section', (tester) async {
    await tester.pumpWidget(const ZnaykaApp());

    await tester.tap(find.text('Олимпиады').last);
    await tester.pumpAndSettle();

    expect(find.text('ОЛИМПИАДЫ'), findsOneWidget);
    expect(find.text('Олимпиада «Эверест»'), findsOneWidget);
  });
}
