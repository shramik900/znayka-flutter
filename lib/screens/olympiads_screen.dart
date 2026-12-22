import 'package:flutter/material.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/progress_indicator.dart';

class OlympiadsScreen extends StatefulWidget {
  const OlympiadsScreen({super.key});

  @override
  State<OlympiadsScreen> createState() => _OlympiadsScreenState();
}

class _OlympiadsScreenState extends State<OlympiadsScreen> {
  final List<Olympiad> olympiads = [
    Olympiad(
      id: 'vseros',
      title: 'Всероссийская олимпиада школьников',
      description: 'Самое престижное соревнование среди школьников России',
      subject: 'Мультипредметная',
      grade: '5-11 классы',
      difficulty: 'Высокий',
      icon: '🏆',
      color: AppTheme.accentGold,
      date: '15 марта 2024',
    ),
    Olympiad(
      id: 'kfu',
      title: 'Олимпиада КФУ',
      description: 'Кировская государственная медицинская академия',
      subject: 'Биология, Химия',
      grade: '7-11 классы',
      difficulty: 'Средний',
      icon: '🎓',
      color: AppTheme.accentBlue,
      date: '20 марта 2024',
    ),
    Olympiad(
      id: 'innopolis',
      title: 'Олимпиада Иннополис',
      description: 'Университет Иннополис по информационным технологиям',
      subject: 'Информатика',
      grade: '9-11 классы',
      difficulty: 'Высокий',
      icon: '💻',
      color: AppTheme.accentPurple,
      date: '25 марта 2024',
    ),
    Olympiad(
      id: 'rus',
      title: 'Русский медвежонок',
      description: 'Самая массовая олимпиада по русскому языку',
      subject: 'Русский язык',
      grade: '3-9 классы',
      difficulty: 'Низкий',
      icon: '🐻',
      color: AppTheme.accentOrange,
      date: '10 апреля 2024',
    ),
    Olympiad(
      id: ' Kangaroo',
      title: 'Кенгуру',
      description: 'Международная математическая олимпиада',
      subject: 'Математика',
      grade: '2-11 классы',
      difficulty: 'Средний',
      icon: '🦘',
      color: AppTheme.accentGreen,
      date: '15 апреля 2024',
    ),
    Olympiad(
      id: 'fizikum',
      title: 'Физикум',
      description: 'Олимпиада по физике МГТУ им. Баумана',
      subject: 'Физика',
      grade: '8-11 классы',
      difficulty: 'Высокий',
      icon: '⚡',
      color: AppTheme.accentRed,
      date: '20 апреля 2024',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Олимпиады'),
        backgroundColor: AppTheme.accentPurple,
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
                'Олимпиады и соревнования',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Покажи свои знания! Участвуй в престижных олимпиадах.',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 24),
              _buildFilterTabs(),
              const SizedBox(height: 20),
              ...olympiads.map((olympiad) => _buildOlympiadCard(olympiad)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Row(
      children: [
        _buildFilterTab('Все', true),
        const SizedBox(width: 8),
        _buildFilterTab('Предстоящие', false),
        const SizedBox(width: 8),
        _buildFilterTab('Прошедшие', false),
        const SizedBox(width: 8),
        _buildFilterTab('Мои результаты', false),
      ],
    );
  }

  Widget _buildFilterTab(String title, bool isSelected) {
    return Card3D(
      onTap: () {
        // Handle filter change
      },
      border: Border.all(
        color: isSelected ? AppTheme.accentPurple : Colors.transparent,
        width: 2,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [AppTheme.accentPurple.withOpacity(0.1), AppTheme.accentPurple.withOpacity(0.05)],
                )
              : null,
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppTheme.accentPurple : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildOlympiadCard(Olympiad olympiad) {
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
                    color: olympiad.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    olympiad.icon,
                    style: TextStyle(
                      fontSize: 32,
                      color: olympiad.color,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        olympiad.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        olympiad.description,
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
                _buildInfoChip('📚 ${olympiad.subject}', olympiad.color),
                const SizedBox(width: 8),
                _buildInfoChip('👥 ${olympiad.grade}', olympiad.color),
                const SizedBox(width: 8),
                _buildInfoChip('🎯 ${olympiad.difficulty}', olympiad.color),
                const SizedBox(width: 8),
                _buildInfoChip('📅 ${olympiad.date}', olympiad.color),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Button3D(
                    text: 'Подготовиться',
                    onPressed: () => _showPreparation(olympiad),
                    color: AppTheme.accentBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Button3D(
                    text: 'Участвовать',
                    onPressed: () => _registerForOlympiad(olympiad),
                    color: olympiad.color,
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
        color: color.withOpacity(0.1),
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

  void _showPreparation(Olympiad olympiad) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Подготовка к ${olympiad.title}'),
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
              'Тренировочные тесты',
              'Пройдите тесты по похожим олимпиадам',
              AppTheme.accentBlue,
            ),
            const SizedBox(height: 12),
            _buildPreparationOption(
              '🎥',
              'Видеолекции',
              'Смотрите видео-разборы сложных заданий',
              AppTheme.accentGreen,
            ),
            const SizedBox(height: 12),
            _buildPreparationOption(
              '📝',
              'Теория',
              'Изучите теоретические материалы',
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

  void _registerForOlympiad(Olympiad olympiad) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Регистрация на ${olympiad.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.emoji_events,
              color: olympiad.color,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Вы уверены, что хотите зарегистрироваться на эту олимпиаду?',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Дата проведения: ${olympiad.date}',
              style: TextStyle(
                fontSize: 14,
                color: olympiad.color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showRegistrationSuccess();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: olympiad.color,
              foregroundColor: Colors.white,
            ),
            child: const Text('Зарегистрироваться'),
          ),
        ],
      ),
    );
  }

  void _showRegistrationSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Регистрация успешна!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: AppTheme.accentGreen,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Вы успешно зарегистрировались на олимпиаду.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Результаты будут доступны после проведения олимпиады.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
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

  void _startPreparation(String type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PreparationScreen(type: type),
      ),
    );
  }
}

class Olympiad {
  final String id;
  final String title;
  final String description;
  final String subject;
  final String grade;
  final String difficulty;
  final String icon;
  final Color color;
  final String date;

  Olympiad({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.grade,
    required this.difficulty,
    required this.icon,
    required this.color,
    required this.date,
  });
}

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
      return 'Отличная подготовка! Вы готовы к олимпиаде!';
    } else if (score >= 500) {
      return 'Хорошая подготовка! Еще немного практики и вы будете готовы.';
    } else {
      return 'Нужно больше подготовки! Не сдавайтесь!';
    }
  }
}