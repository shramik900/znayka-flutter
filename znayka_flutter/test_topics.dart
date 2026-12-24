import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/data/curriculum.dart';

void main() {
  test('Check math topics for class 3', () {
    final topics = topicsFor('Математика', 3);
    print('Math topics for class 3: $topics');
    expect(topics, isNotEmpty);
    expect(topics, contains('Доли и простые дроби'));
  });
}