import 'package:flutter/material.dart';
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

  tearDown(() {
    // Each test restores the test viewport below; no app state leaks between sizes.
  });

  testWidgets('phone portrait keeps bottom navigation and opens the drawer', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('Дошкольникам'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tablet portrait uses the compact vertical navigation rail', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Школа'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop shows the complete Figma sidebar and wide home composition', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    for (final label in [
      'Главная',
      'Школа',
      'Классы',
      'Олимпиады',
      'Экзамены',
      'Игры',
      'Достижения',
      'Настройки',
      'Помощь',
    ]) {
      expect(find.text(label), findsWidgets, reason: 'Desktop sidebar is missing $label');
    }
    expect(find.text('Привет, Знайка!'), findsOneWidget);
    expect(find.text('Открой свой предмет'), findsOneWidget);
    expect(find.text('Твоя учебная активность'), findsOneWidget);
    expect(find.text('78%'), findsNothing, reason: 'Dashboard must not invent a completion percentage');
    expect(find.text('Предметы для 7 класса'), findsOneWidget);
    await tester.drag(find.descendant(of: find.byKey(const ValueKey('desktop-sidebar')), matching: find.byType(SingleChildScrollView)), const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Помощь').last);
    await tester.tap(find.text('Помощь').last);
    await tester.pumpAndSettle();
    expect(find.text('Как пользоваться Знайкой'), findsOneWidget);
    await tester.tap(find.text('Понятно'));
    await tester.pumpAndSettle();
        final layoutException = tester.takeException();
    if (layoutException != null) {
      debugDumpRenderTree();
    }
    expect(layoutException, isNull);
  });

  testWidgets('landscape tablet keeps vertical navigation without horizontal overflow', (tester) async {
    tester.view.physicalSize = const Size(1024, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    // The landscape tablet has enough width for the approved split welcome/hero
    // header; it must not fall back to the tall phone composition.
    final welcomeLogo = find.byWidgetPredicate(
      (widget) => widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName == 'assets/images/logo_book.png',
    );
    final heroBackground = find.byWidgetPredicate(
      (widget) => widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName == 'assets/images/bg_sky.png',
    );
    expect(welcomeLogo, findsOneWidget);
    expect(heroBackground, findsOneWidget);
    expect(tester.getTopLeft(heroBackground).dx, greaterThan(tester.getTopLeft(welcomeLogo).dx));
    expect(tester.takeException(), isNull);
  });
  testWidgets('short desktop viewport keeps the sidebar scrollable without overflow', (tester) async {
    tester.view.physicalSize = const Size(1440, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.pumpAndSettle();

    expect(find.text('Главная'), findsWidgets);
    expect(find.text('Бонусы и награды'), findsOneWidget);
        final layoutException = tester.takeException();
    if (layoutException != null) {
      debugDumpRenderTree();
    }
    expect(layoutException, isNull);
  });


  testWidgets('drawer Exams opens exam preparation instead of Olympiads', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Экзамены').last);
    await tester.pumpAndSettle();

    expect(find.text('Подготовка к контрольным и экзаменам'), findsOneWidget);
    expect(find.text('Олимпиады России и Татарстана'), findsNothing);

    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 класс').last);
    await tester.pumpAndSettle();
    expect(find.text('Предметы для 3 класса'), findsOneWidget);
    expect(SaveManager.instance.schoolClass, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short landscape phone uses scrollable compact navigation without overflow', (tester) async {
    tester.view.physicalSize = const Size(873, 393);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Открытия'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('discovery opens as its own destination', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.drag(find.descendant(of: find.byType(Drawer), matching: find.byType(ListView)), const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мир открытий').last);
    await tester.pumpAndSettle();
    expect(find.text('Выбери приключение'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile and achievements open as their own destination', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.drag(find.descendant(of: find.byType(Drawer), matching: find.byType(ListView)), const Offset(0, -620));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Профиль и достижения').last);
    await tester.pumpAndSettle();
    expect(find.text('Твои достижения'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('quick access opens functional section shortcuts', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ZnaykaApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.drag(find.descendant(of: find.byType(Drawer), matching: find.byType(ListView)), const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Быстрый доступ').last);
    await tester.pumpAndSettle();
    expect(find.text('Быстрый доступ'), findsOneWidget);
    await tester.tap(find.text('Мир открытий'));
    await tester.pumpAndSettle();
    expect(find.text('Выбери приключение'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

}
