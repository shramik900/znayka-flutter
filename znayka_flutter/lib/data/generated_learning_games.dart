/// Gemini-authored short educational game scenarios for later app integration.
///
/// Scenarios are reviewed in a pull request before they are included in the app.
class GeneratedLearningGame {
  const GeneratedLearningGame({
    required this.title,
    required this.subject,
    required this.schoolClass,
    required this.ageGroup,
    required this.topic,
    required this.durationMinutes,
    required this.learningGoal,
    required this.materials,
    required this.rules,
    required this.steps,
    required this.successCriteria,
    required this.accessibilityNotes,
  });

  final String title;
  final String subject;

  /// 0 means preschool; 1–11 are school grades.
  final int schoolClass;
  final String ageGroup;
  final String topic;
  final int durationMinutes;
  final String learningGoal;
  final List<String> materials;
  final List<String> rules;
  final List<String> steps;
  final String successCriteria;
  final String accessibilityNotes;
}

const List<GeneratedLearningGame> generatedLearningGames = [];
