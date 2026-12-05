import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/data/ticket_engine.dart';

void main() {
  test('first-grade addition and subtraction ticket has four complete stages', () {
    final ticket = learningTicketFor(
      'Математика',
      'Сложение и вычитание в пределах 10',
      1,
    );
    expect(ticket, isNotNull);
    expect(ticket!.isComplete, isTrue);
    expect(ticket.tasks, hasLength(20));
    expect(ticket.stages.map((stage) => stage.tasks.length), [5, 5, 5, 5]);
    expect(ticket.tasks.map((task) => task.prompt).toSet(), hasLength(20));
    expect(ticket.tasks.map((task) => task.kind).toSet().length, greaterThan(3));
  });

  test('task checking handles exact answers and pair matching', () {
    final ticket = learningTicketFor(
      'Математика',
      'Сложение и вычитание в пределах 10',
      1,
    )!;
    expect(ticket.tasks.first.check('7'), isTrue);
    expect(ticket.tasks.first.check('6'), isFalse);
    final matching = ticket.tasks.firstWhere((task) => task.kind == TicketTaskKind.match);
    expect(matching.checkPairs(matching.pairs), isTrue);
    expect(matching.checkPairs({'2 + 1': '5'}), isFalse);
  });

  test('unwritten topics do not receive unrelated sample questions', () {
    expect(
      learningTicketFor('История', 'Древняя Греция', 5),
      isNull,
    );
  });

  test('first-grade Russian sounds and letters ticket has 20 distinct tasks', () {
    final ticket = learningTicketFor(
      'Русский язык',
      'Звуки и буквы',
      1,
    );

    expect(ticket, isNotNull);
    expect(ticket!.isComplete, isTrue);
    expect(ticket.tasks, hasLength(20));
    expect(ticket.stages.map((stage) => stage.tasks.length), [5, 5, 5, 5]);
    expect(ticket.tasks.map((task) => task.prompt).toSet(), hasLength(20));
    expect(ticket.tasks.map((task) => task.kind).toSet().length, greaterThan(3));
    expect(ticket.tasks.every((task) => task.hint.isNotEmpty), isTrue);
    expect(ticket.tasks.every((task) => task.explanation.isNotEmpty), isTrue);
  });
}
