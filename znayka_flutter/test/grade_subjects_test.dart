import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/screens/school_screen.dart';
import 'package:znayka/theme/app_theme.dart';

void main() {
  test('subject lists follow ФГОС and Tatarstan grade groups', () {
    final g14 = SubjectsData.grades1_4.map((s) => s.name).toList();
    expect(g14, [
      'Математика',
      'Русский язык',
      'Литературное чтение',
      'Окружающий мир',
      'Английский язык',
      'Информатика',
      'Татарский язык',
      'ИЗО',
      'Музыка',
    ]);
    for (final forbidden in ['Физика', 'Химия', 'Биология', 'История']) {
      expect(g14, isNot(contains(forbidden)));
    }

    final g59 = SubjectsData.grades5_9.map((s) => s.name).toList();
    expect(g59.length, 15);
    expect(g59, containsAll([
      'Алгебра',
      'Геометрия',
      'Обществознание',
      'Татарская литература',
      'Физика',
      'Химия',
      'Биология',
      'История',
    ]));

    final g1011 = SubjectsData.grades10_11.map((s) => s.name).toList();
    expect(g1011.length, 14);
    expect(g1011, containsAll([
      'Алгебра и начала анализа',
      'Геометрия',
      'Вероятность и статистика',
      'Обществознание',
    ]));
    expect(g1011, isNot(contains('Математика')));

    expect(SubjectsData.subjectsForGroup(0), same(SubjectsData.grades1_4));
    expect(SubjectsData.subjectsForGroup(1), same(SubjectsData.grades5_9));
    expect(SubjectsData.subjectsForGroup(2), same(SubjectsData.grades10_11));
  });

  testWidgets('school tab switches subject list and uses square scrollable grid',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const SchoolScreen()),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Физика'), findsNothing);
    expect(find.text('Музыка'), findsWidgets);

    final portraitGrid = tester.widget<GridView>(find.byType(GridView));
    final portraitDelegate =
        portraitGrid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(portraitDelegate.crossAxisCount, 3);
    expect(portraitDelegate.childAspectRatio, 1.0);
    expect(portraitGrid.physics, isA<BouncingScrollPhysics>());

    await tester.tap(find.text('5-9 классы'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Алгебра'), findsWidgets);
    expect(find.text('Музыка'), findsNothing);

    await tester.tap(find.text('10-11 классы'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Алгебра и начала анализа'), findsWidgets);
    expect(find.text('Алгебра'), findsNothing);
  });

  testWidgets('landscape school grid scrolls with 4 columns and 1.15 ratio',
      (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const SchoolScreen()),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final grid = tester.widget<GridView>(find.byType(GridView));
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, 4);
    expect(delegate.childAspectRatio, 1.15);
    expect(grid.physics, isA<BouncingScrollPhysics>());
  });
}
