import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/data/curriculum.dart';
import 'package:znayka/data/subjects.dart';

void main() {
  test('every visible subject has an explicit topic list for each available grade', () {
    for (final subject in subjects) {
      for (var grade = subject.minClass; grade <= subject.maxClass; grade++) {
        expect(
          topicsFor(subject.title, grade),
          isNotEmpty,
          reason: '${subject.title}, $grade класс должен иметь отдельный список тем',
        );
      }
    }
  });

  test('authored curriculum has no empty or duplicate topic names', () {
    expect(validateCurriculum(), isEmpty);
  });
}
