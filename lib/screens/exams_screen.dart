import 'package:flutter/material.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/progress_indicator.dart';

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  final List<Exam> exams = [
    Exam(
      id: 'vpr',
      title: 'Всероссийская проверочная работа',
      description: 'Единый стандарт оценки знаний школьников',
      subject: 'Мультипредметная',
      grade: '5-11 классы',
      year: '2024',
      icon: '📊',
      color: AppTheme.accentBlue,
      date: 'Апрель 2024',
    ),
    Exam(
      id: 'ege',
      title: 'Единый государственный экзамен',
      description: 'Основной экзамен для поступления в вузы',
      subject: 'Русский язык, Математика',
      grade: '11 класс',
      year: '2024',
      icon: '🎓',
      color: AppTheme.accentPurple,
      date: 'Май-июнь 2024',
    ),
    Exam(
      id: 'oge',
      title: 'Основной государственный экзамен',
      description: 'Экзамен для 9 классов',
      subject: 'Русский язык, Математика',
      grade: '9 класс',
      year: '2024',
      icon: '📝',
      color: AppTheme.accentGreen,
      date: 'Май-июнь 2024',
    ),
    Exam(
      id: 'gia',
      title: 'Государственная итоговая аттестация',
      description: 'Аттестация за основной курс обучения',
      subject: 'Мультипредметная',
      grade: '9 класс',
      year: '2024',
      icon: '📋',
      color: AppTheme.accentOrange,
      date: 'Июнь 2024',
    ),
    Exam(
      id: 'pisa',
      title: 'Тест PISA',
      description: 'Международная оценка образовательных достижений',
      subject: 'Мультипредметная',
      grade: '15-летние',
      year: '2024',
      icon: '🌍',
      color: AppTheme.accentGold,
      date: 'Май 2024',
    ),
    Exam(
      id: 'ct',
      title: 'Централизованное тестирование',
      description: 'Тестирование для поступления в колледжи',
      subject: 'Мультипредметная',
      grade: '9-11 классы',
      year: '2024',
      icon: '📈',
      color: AppTheme.accentRed,
      date: 'Апрель-май 2024',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Экзамены'),
        backgroundColor: AppTheme.accentGreen,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.skyGradient,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Экзамены и аттестация',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Подготовка к важным экзаменам и аттестациям.',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 24),
              _buildExamCategories(),
              const SizedBox(height: 20),
              ...exams.map((exam) => _buildExamCard(exam)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExamCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Категории экзаменов',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildCategoryCard('🏫 Школьные', 'ВПР, ГИА', AppTheme.accentBlue),
            const SizedBox(width: 12),
            _buildCategoryCard('🎓 Поступление', 'ЕГЭ, ОГЭ', AppTheme.accentPurple),
            const SizedBox(width: 12),
            _buildCategoryCard('🌍 Международные', 'PISA, TIMSS', AppTheme.accentGreen),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryCard(String title, String description, Color color) {
    return Expanded(
      child: Card3D(
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExamCard(Exam exam) {
    return Card3D(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: exam.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    exam.icon,
                    style: TextStyle(
                      fontSize: 32,
                      color: exam.color,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exam.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        exam.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildInfoChip('📚 ${exam.subject}', exam.color),
                const SizedBox(width: 8),
                _buildInfoChip('👥 ${exam.grade}', exam.color),
                const SizedBox(width: 8),
                _buildInfoChip('📅 ${exam.year}', exam.color),
                const SizedBox(width: 8),
                _buildInfoChip('🗓️ ${exam.date}', exam.color),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Button3D(
                    text: 'Подготовиться',
                    onPressed: () => _showPreparation(exam),
                    color: AppTheme.accentBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Button3D(
                    text: 'Пройти тест',
                    onPressed: () => _startTest(exam),
                    color: exam.color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showPreparation(Exam exam) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Подготовка к ${exam.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Выберите тип подготовки:',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            _buildPreparationOption(
              '📖',
              'Теория и конспекты',
              'Изучите основные темы и формулы',
              AppTheme.accentBlue,
            ),
            const SizedBox(height: 12),
            _buildPreparationOption(
              '🎯',
              'Тренажер',
              'Практикуйтесь на типовых заданиях',
              AppTheme.accentGreen,
            ),
            const SizedBox(height: 12),
            _buildPreparationOption(
              '⏱️',
              'Таймер',
              'Тренируйтесь в условиях экзамена',
              AppTheme.accentOrange,
            ),
            const SizedBox(height: 12),
            _buildPreparationOption(
              '📊',
              'Анализ ошибок',
              'Узнайте свои слабые места',
              AppTheme.accentPurple,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
        ],
      ),
    );
  }

  Widget _buildPreparationOption(String icon, String title, String description, Color color) {
    return Card3D(
      onTap: () {
        Navigator.pop(context);
        _startPreparation(title);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Text(
              icon,
              style: const TextStyle(
                fontSize: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: color,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _startTest(Exam exam) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExamTestScreen(exam: exam),
      ),
    );
  }

  void _startPreparation(String type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PreparationScreen(type: type),
      ),
    );
  }
}

class Exam {
  final String id;
  final String title;
  final String description;
  final String subject;
  final String grade;
  final String year;
  final String icon;
  final Color color;
  final String date;

  Exam({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.grade,
    required this.year,
    required this.icon,
    required this.color,
    required this.date,
  });
}

class ExamTestScreen extends StatefulWidget {
  final Exam exam;

  const ExamTestScreen({super.key, required this.exam});

  @override
  State<ExamTestScreen> createState() => _ExamTestScreenState();
}

class _ExamTestScreenState extends State<ExamTestScreen> {
  int currentQuestion = 1;
  int score = 0;
  bool testComplete = false;
  int timeLeft = 1800; // 30 minutes

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Экзамен: ${widget.exam.title}'),
        backgroundColor: widget.exam.color,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.skyGradient,
        ),
        child: Column(
          children: [
            _buildTestHeader(),
            const SizedBox(height: 20),
            if (!testComplete) _buildTestContent() else _buildTestResults(),
          ],
        ),
      ),
    );
  }

  Widget _buildTestHeader() {
    return Card3D(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Вопрос $currentQuestion из 20',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                LinearProgress3D(
                  progress: currentQuestion / 20,
                  height: 6,
                  progressColor: widget.exam.color,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Время',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              Text(
                _formatTime(timeLeft),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTestContent() {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card3D(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text(
                    'Задание',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _generateQuestion(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Варианты ответов:',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ..._generateAnswers().map((answer) => _buildAnswerButton(answer)),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerButton(String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card3D(
        onTap: () => _checkAnswer(answer),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.circle_outlined,
                  color: Colors.black,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  answer,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTestResults() {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card3D(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text(
                    'Экзамен завершен!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CircularProgress3D(
                    progress: score / 2000,
                    size: 100,
                    text: '${(score / 20).toInt()}%',
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ваш результат: $score баллов',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentGold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _getResultMessage(),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Button3D(
                          text: 'Посмотреть результаты',
                          onPressed: () => _showDetailedResults(),
                          color: AppTheme.accentBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Button3D(
                          text: 'В меню',
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _generateQuestion() {
    // Generate questions based on exam type
    switch (widget.exam.id) {
      case 'vpr':
        return 'Вычислите: 2.5 × 4 + 3.7 ÷ 0.5';
      case 'ege':
        return 'Найдите корень уравнения: x² - 5x + 6 = 0';
      case 'oge':
        return 'Примените правило правой руки для определения направления силы Лоренца.';
      case 'gia':
        return 'Какой процесс происходит в клетке при фотосинтезе?';
      default:
        return 'Вопрос?';
    }
  }

  List<String> _generateAnswers() {
    // Generate answers based on question
    switch (widget.exam.id) {
      case 'vpr':
        return ['12.5', '15.2', '18.4', '21.3'];
      case 'ege':
        return ['x = 2, x = 3', 'x = 1, x = 6', 'x = -2, x = -3', 'x = 0, x = 5'];
      case 'oge':
        return ['Вверх', 'Вниз', 'Влево', 'Вправо'];
      case 'gia':
        return ['Дыхание', 'Питание', 'Синтез глюкозы', 'Размножение'];
      default:
        return ['Ответ 1', 'Ответ 2', 'Ответ 3', 'Ответ 4'];
    }
  }

  void _checkAnswer(String answer) {
    // Simple scoring logic
    setState(() {
      score += 100;
      currentQuestion++;
      
      if (currentQuestion > 20) {
        testComplete = true;
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _getResultMessage() {
    if (score >= 1600) {
      return 'Отличный результат! Вы готовы к экзамену!';
    } else if (score >= 1200) {
      return 'Хороший результат! Еще немного практики.';
    } else if (score >= 800) {
      return 'Удовлетворительный результат. Нужно больше подготовки.';
    } else {
      return 'Низкий результат. Рекомендуется дополнительная подготовка.';
    }
  }

  void _showDetailedResults() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Детальные результаты'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildResultItem('Математика', 850, 'Хороший'),
            _buildResultItem('Русский язык', 750, 'Удовлетворительный'),
            _buildResultItem('Физика', 900, 'Отличный'),
            _buildResultItem('Общий балл', score, _getResultMessage()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(String subject, int score, String grade) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              subject,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black,
              ),
            ),
          ),
          Text(
            '$score',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.accentGold,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            grade,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

// Reuse PreparationScreen from olympiads_screen.dart
class PreparationScreen extends StatefulWidget {
  final String type;

  const PreparationScreen({super.key, required this.type});

  @override
  State<PreparationScreen> createState() => _PreparationScreenState();
}

class _PreparationScreenState extends State<PreparationScreen> {
  int currentQuestion = 1;
  int score = 0;
  bool testComplete = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Подготовка: ${widget.type}'),
        backgroundColor: AppTheme.accentBlue,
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
            if (!testComplete) _buildTestContent() else _buildTestResults(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressHeader() {
    return Card3D(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Вопрос $currentQuestion из 10',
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
    );
  }

  Widget _buildTestContent() {
    return Expanded(
      child: SingleChildScrollView(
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
                    _generateQuestion(),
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
            ..._generateAnswers().map((answer) => _buildAnswerButton(answer)),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerButton(String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card3D(
        onTap: () => _checkAnswer(answer),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Text(
            answer,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTestResults() {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card3D(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text(
                    'Подготовка завершена!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CircularProgress3D(
                    progress: score / 1000,
                    size: 100,
                    text: '${(score / 10).toInt()}%',
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ваш результат: $score очков',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentGold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _getResultMessage(),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Button3D(
                          text: 'Попробовать еще',
                          onPressed: () {
                            setState(() {
                              score = 0;
                              currentQuestion = 1;
                              testComplete = false;
                            });
                          },
                          color: AppTheme.accentBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Button3D(
                          text: 'В меню',
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _generateQuestion() {
    // Generate questions based on preparation type
    switch (widget.type) {
      case 'Тренировочные тесты':
        return 'Какой элемент имеет атомный номер 6?';
      case 'Видеолекции':
        return 'Что такое фотосинтез?';
      case 'Теория':
        return 'Какое уравнение описывает второй закон Ньютона?';
      default:
        return 'Вопрос?';
    }
  }

  List<String> _generateAnswers() {
    // Generate answers based on question
    return ['Водород', 'Углерод', 'Кислород', 'Азот'];
  }

  void _checkAnswer(String answer) {
    // Simple scoring logic
    setState(() {
      score += 100;
      currentQuestion++;
      
      if (currentQuestion > 10) {
        testComplete = true;
      }
    });
  }

  String _getResultMessage() {
    if (score >= 800) {
      return 'Отличная подготовка! Вы готовы к экзамену!';
    } else if (score >= 500) {
      return 'Хорошая подготовка! Еще немного практики.';
    } else {
      return 'Нужно больше подготовки! Не сдавайтесь!';
    }
  }
}