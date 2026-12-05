import 'package:flutter_test/flutter_test.dart';
import 'package:znayka/data/generated_learning_games.dart';
void main() {
 test('authored game scenarios are populated and complete', () {
  expect(generatedLearningGames,isNotEmpty);
  expect(generatedLearningGames.map((g)=>g.id).toSet().length,generatedLearningGames.length);
  for(final game in generatedLearningGames) {
   expect(game.title,isNotEmpty); expect(game.learningGoal,isNotEmpty);
   expect(game.materials,isNotEmpty); expect(game.rules,isNotEmpty);
   expect(game.steps.length,greaterThanOrEqualTo(4));
   expect(game.successCriteria,isNotEmpty);
   expect(game.schoolClass,inInclusiveRange(1,11));
  }
 });
 test('catalog filters by grade and subject without template fallback', () {
  expect(gamesForClass(1).single.id,'math1_number_bridge');
  expect(gamesForSubject('Химия').single.id,'chemistry8_atom_builder');
  expect(gamesForClass(9),isEmpty);
 });
}
