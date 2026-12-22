import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:znayka/models/subject_model.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/progress_indicator.dart';

class LessonScreen extends StatefulWidget {
  final Subject subject;
  final Lesson lesson;

  const LessonScreen({super.key, required this.subject, required this.lesson});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int currentQuestionIndex = 0;
  int score = 0;
  bool isAnswered = false;
  bool isCorrect = false;
  late List<bool> questionResults;

  @override
  void initState() {
    super.initState();
    questionResults = List.filled(widget.lesson.questions.length, false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson.title),
        backgroundColor: widget.subject.color,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.skyGradient,
        ),
        child: Column(
          children: [
            _buildProgressHeader(),
            const SizedBox(height: 20),
            Expanded(
              child: _buildQuestionContent(),
            ),
            if (isAnswered) _buildFeedbackCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressHeader() {
    return Card3D(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Вопрос ${currentQuestionIndex + 1} из ${widget.lesson.questions.length}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              Text(
                'Очки: $score',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgress3D(
            progress: (currentQuestionIndex + 1) / widget.lesson.questions.length,
            height: 8,
            progressColor: widget.subject.color,
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionContent() {
    if (currentQuestionIndex >= widget.lesson.questions.length) {
      return _buildResultsScreen();
    }

    final question = widget.lesson.questions[currentQuestionIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card3D(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  'Вопрос',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  question.text,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ...question.options.map((option) => _buildAnswerButton(option)),
        ],
      ),
    );
  }

  Widget _buildAnswerButton(String option) {
    final question = widget.lesson.questions[currentQuestionIndex];
    final isCorrectAnswer = option == question.correctAnswer;
    final isSelected = isAnswered && option == question.correctAnswer;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        child: Card3D(
          onTap: isAnswered ? null : () => _checkAnswer(option),
          border: Border.all(
            color: isAnswered
                ? (isCorrectAnswer ? Colors.green : Colors.red)
                : Colors.transparent,
            width: 2,
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: isAnswered
                  ? (isCorrectAnswer
                      ? LinearGradient(
                          colors: [Colors.green.withOpacity(0.1), Colors.green.withOpacity(0.05)],
                        )
                      : LinearGradient(
                          colors: [Colors.red.withOpacity(0.1), Colors.red.withOpacity(0.05)],
                        ))
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isSelected ? widget.subject.color : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 16,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    option,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? widget.subject.color : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _checkAnswer(String selectedAnswer) {
    final question = widget.lesson.questions[currentQuestionIndex];
    final correct = selectedAnswer == question.correctAnswer;
    
    setState(() {
      isAnswered = true;
      isCorrect = correct;
      questionResults[currentQuestionIndex] = correct;
      
      if (correct) {
        score += 100;
      }
    });

    // Auto-advance after 2 seconds
    SchedulerBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            currentQuestionIndex++;
            isAnswered = false;
            isCorrect = false;
          });
        }
      });
    });
  }

  Widget _buildFeedbackCard() {
    final question = widget.lesson.questions[currentQuestionIndex];
    final isLastQuestion = currentQuestionIndex >= widget.lesson.questions.length - 1;

    return Card3D(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                color: isCorrect ? Colors.green : Colors.red,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                isCorrect ? 'Правильно!' : 'Неправильно!',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isCorrect ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            question.explanation,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Button3D(
            text: isLastQuestion ? 'Завершить урок' : 'Следующий вопрос',
            onPressed: () {
              if (isLastQuestion) {
                Navigator.pop(context);
                _showLessonCompleteDialog();
              } else {
                setState(() {
                  currentQuestionIndex++;
                  isAnswered = false;
                  isCorrect = false;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResultsScreen() {
    final correctCount = questionResults.where((r) => r).length;
    final totalCount = questionResults.length;
    final percentage = (correctCount / totalCount * 100).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card3D(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  'Урок завершен!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                CircularProgress3D(
                  progress: correctCount / totalCount,
                  size: 120,
                  text: '$percentage%',
                  textStyle: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Правильных ответов: $correctCount из $totalCount',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Набранные очки: $score',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.accentGold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Button3D(
            text: 'Вернуться к предметам',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showLessonCompleteDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Поздравляем!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.celebration,
              color: AppTheme.accentOrange,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Вы успешно завершили урок!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Вы получили ${widget.lesson.coinsReward} монет!',
              style: const TextStyle(
                fontSize: 16,
                color: AppTheme.accentGold,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отлично!'),
          ),
        ],
      ),
    );
  }
}