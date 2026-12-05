import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/core/widgets/toy_subject_card.dart';

void main() {
  test('subject themes use existing SVG art and provide fallbacks', () {
    final math = ToySubjectTheme.forTitle('Математика');
    expect(math.assetPath, 'assets/images/subject_math.svg');
    expect(math.emoji, '📐');

    final technology = ToySubjectTheme.forTitle('Труд (технология)');
    expect(technology.assetPath, isNull);
    expect(technology.emoji, '🛠️');
  });

  testWidgets('toy subject card announces its title and opens on tap',
      (tester) async {
    final semantics = tester.ensureSemantics();
    addTearDown(semantics.dispose);
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 170,
              height: 170,
              child: ToySubjectCard(
                subject: ToySubjectTheme.forTitle('Труд (технология)'),
                onTap: () => taps++,
                compact: true,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Труд (технология)'), findsOneWidget);
    expect(find.bySemanticsLabel('Труд (технология)'), findsOneWidget);
    semantics.dispose();
    await tester.tap(find.byType(ToySubjectCard));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
