import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/services/save_manager.dart';
import '../../widgets/game_app_bar.dart';
import '../../widgets/pixar_sky_background.dart';

class LogicScreen extends StatefulWidget {
  const LogicScreen({super.key});

  @override
  State<LogicScreen> createState() => _LogicScreenState();
}

class _LogicScreenState extends State<LogicScreen> {
  int _stars = 0;
  int _currentTaskIndex = 0;
  bool _showSuccess = false;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
    VoiceManager.instance.speak('Развиваем логическое мышление!');
  }

  static final _findDifferentTasks = [
    {
      'items': ['🍎', '🍎', '🍎', '🍌'],
      'correct': 3,
      'voice': 'Найди лишнее! Яблоко или банан?'
    },
    {
      'items': ['🐶', '🐶', '🐱', '🐶'],
      'correct': 2,
      'voice': 'Найди лишнее! Собака или кошка?'
    },
    {
      'items': ['🚗', '🚗', '🚗', '✈️'],
      'correct': 3,
      'voice': 'Найди лишнее! Машина или самолёт?'
    },
  ];

  static final _continueSequenceTasks = [
    {
      'sequence': ['🔴', '🔵', '🔴', '🔵', '?'],
      'correct': 0,
      'options': ['🔴', '🔵', '🟢', '🟡'],
      'voice': 'Продолжи ряд: красный, синий, красный, синий, какой цвет будет дальше?'
    },
    {
      'sequence': ['🌟', '⭐', '🌟', '⭐', '?'],
      'correct': 1,
      'options': ['🌟', '⭐', '🌙', '☀️'],
      'voice': 'Продолжи ряд: звезда, звезда, звезда, звезда, что будет дальше?'
    },
    {
      'sequence': ['🔺', '⬜', '🔺', '⬜', '?'],
      'correct': 0,
      'options': ['🔺', '⬜', '🔴', '🔵'],
      'voice': 'Продолжи ряд: треугольник, квадрат, треугольник, квадрат, что будет дальше?'
    },
  ];

  String get _currentTaskType => _currentTaskIndex < 3 ? 'Найди лишнее' : 'Продолжи ряд';
  Map<String, dynamic> get _currentTask => _currentTaskIndex < 3 
      ? _findDifferentTasks[_currentTaskIndex]
      : _continueSequenceTasks[_currentTaskIndex - 3];

  void _checkAnswer(int selectedIndex) {
    setState(() {
      _showSuccess = true;
      _stars++;
      SaveManager.instance.addStars(1);
    });
    
    if (_currentTaskIndex < 3) {
      VoiceManager.instance.speak('Молодец! Правильно!');
    } else {
      VoiceManager.instance.speak('Молодец! Правильно!');
    }
  }

  void _nextTask() {
    setState(() {
      _showSuccess = false;
      _currentTaskIndex = (_currentTaskIndex + 1) % 6;
    });
    
    if (_currentTaskIndex < 3) {
      VoiceManager.instance.speak(_findDifferentTasks[_currentTaskIndex]['voice'] as String);
    } else {
      VoiceManager.instance.speak(_continueSequenceTasks[_currentTaskIndex - 3]['voice'] as String);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GameAppBar(title: 'Логика'),
      body: PixarSkyBackground(
        child: Column(
          children: [
            // Верхняя 3D-шапка
            Container(
              height: 120,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFE6F3FF),
                    Color(0xFFB3D9FF),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.8),
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF4A90E2).withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Маскот
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF9AD9FF),
                            Color(0xFF2B8CFF),
                            Color(0xFF0D5CE5),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF0D5CE5).withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/robot_z.png',
                          fit: BoxFit.contain,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Логика и Найди лишнее',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1E5A8E),
                            shadows: [
                              Shadow(
                                color: Colors.white,
                                offset: Offset(0, 1),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Развиваем логическое мышление!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2E7BC6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              '⭐ Звёзды: $_stars',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFB17A00),
                              ),
                            ),
                            const SizedBox(width: 16),
                            GestureDetector(
                              onTap: () {
                                VoiceManager.instance.speak(_currentTask['voice']);
                              },
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF9AD9FF),
                                      Color(0xFF2B8CFF),
                                      Color(0xFF0D5CE5),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF0D5CE5).withValues(alpha: 0.4),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.volume_up_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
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
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Заголовок задания
                    Container(
                      width: double.infinity,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFF0E6FF),
                            Color(0xFFD4BBFF),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF0D5CE5).withValues(alpha: 0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _currentTaskType,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E5A8E),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Задание
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            // Последовательность или предметы
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFFFFE7A8),
                                      Color(0xFFFFD966),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF0D5CE5).withValues(alpha: 0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    children: List.generate(_currentTaskIndex < 3 
                                        ? _currentTask['items'].length 
                                        : _currentTask['sequence'].length, (index) {
                                      final item = _currentTaskIndex < 3 
                                          ? _currentTask['items'][index]
                                          : _currentTask['sequence'][index];
                                      
                                      return Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12),
                                          color: Colors.white.withValues(alpha: 0.9),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Color(0xFF0D5CE5).withValues(alpha: 0.2),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(
                                            item,
                                            style: TextStyle(fontSize: 24),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Варианты ответов (только для "Продолжи ряд")
                            if (_currentTaskIndex >= 3) ...[
                              Text(
                                'Выбери правильный ответ:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E5A8E),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Expanded(
                                child: Container(
                                  child: GridView.builder(
                                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 16,
                                      mainAxisSpacing: 16,
                                      childAspectRatio: 1.2,
                                    ),
                                    itemCount: _currentTask['options'].length,
                                    itemBuilder: (context, index) {
                                      final option = _currentTask['options'][index];
                                      final isCorrect = index == _currentTask['correct'];
                                      
                                      return GestureDetector(
                                        onTap: () => _checkAnswer(index),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(20),
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: isCorrect
                                                  ? [
                                                      Color(0xFFDDF4E5),
                                                      Color(0xFFB3E0CC),
                                                    ]
                                                  : [
                                                      Color(0xFFE9DFFF),
                                                      Color(0xFFD4BBFF),
                                                    ],
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Color(0xFF0D5CE5).withValues(alpha: 0.3),
                                                blurRadius: 12,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: Center(
                                            child: Text(
                                              option,
                                              style: TextStyle(
                                                fontSize: 32,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Кнопка "Дальше"
                    GestureDetector(
                      onTap: _nextTask,
                      child: Container(
                        height: 50,
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFE9DFFF),
                              Color(0xFFD4BBFF),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF0D5CE5).withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            'Дальше',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E5A8E),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}