/// Carefully reviewed, AI-assisted practice questions.
///
/// Gemini may add entries to [generatedPracticeQuestions] through the
/// dedicated GitHub workflow. The app uses these only for an exact subject,
/// grade and topic match; existing authored questions remain the fallback.
class GeneratedPracticeQuestion {
  const GeneratedPracticeQuestion({
    required this.subject,
    required this.schoolClass,
    required this.topicContains,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String subject;
  final int schoolClass;
  final String topicContains;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

const List<GeneratedPracticeQuestion> generatedPracticeQuestions = [];

GeneratedPracticeQuestion? generatedPracticeQuestionFor(
  String subject,
  String topic,
  int schoolClass,
) {
  final normalizedTopic = topic.toLowerCase();
  for (final question in generatedPracticeQuestions) {
    if (question.subject == subject &&
        question.schoolClass == schoolClass &&
        normalizedTopic.contains(question.topicContains.toLowerCase())) {
      return question;
    }
  }
  return null;
}
