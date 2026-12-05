import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/data/learning_pathway.dart';

void main() {
  test('age bands adapt to primary, middle and senior school', () {
    expect(learningAgeBandFor(1), LearningAgeBand.primary);
    expect(learningAgeBandFor(4), LearningAgeBand.primary);
    expect(learningAgeBandFor(5), LearningAgeBand.middle);
    expect(learningAgeBandFor(7), LearningAgeBand.middle);
    expect(learningAgeBandFor(8), LearningAgeBand.senior);
    expect(learningAgeBandFor(11), LearningAgeBand.senior);
  });

  test('ticket blueprint contains four consecutive blocks of five', () {
    expect(ticketQuestionCount, 20);
    expect(ticketStages, hasLength(4));
    expect(ticketStages.map((stage) => stage.questionCount), everyElement(5));
    expect(ticketStages.first.firstQuestion, 1);
    expect(ticketStages.last.lastQuestion, 20);
    for (var i = 1; i < ticketStages.length; i++) {
      expect(ticketStages[i].firstQuestion, ticketStages[i - 1].lastQuestion + 1);
    }
  });

  test('school year topics are split into four complete quarters', () {
    final quarters = topicsByQuarter(List.generate(11, (i) => 'Тема $i'));
    expect(quarters, hasLength(4));
    expect(quarters.expand((quarter) => quarter).toList(), hasLength(11));
    expect(quarters.expand((quarter) => quarter).toSet(), hasLength(11));
  });

  test('all requested activity types have visible labels', () {
    for (final kind in LearningActivityKind.values) {
      expect(learningActivityTitle(kind), isNotEmpty);
    }
  });
}
