import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/data/generated_practice.dart';

void main() {
  test('generated practice lookup never crosses subject or grade', () {
    expect(
        generatedPracticeQuestionFor('Математика', 'Сложение и вычитание', 1),
        isNull);
    expect(
        generatedPracticeQuestionFor('Русский язык', 'Сложение и вычитание', 1),
        isNull);
    expect(
        generatedPracticeQuestionFor('Математика', 'Сложение и вычитание', 2),
        isNull);
  });
}
