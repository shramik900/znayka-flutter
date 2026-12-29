import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/services/save_manager.dart';
import '../../widgets/game_app_bar.dart';
import '../../widgets/pixar_sky_background.dart';

class CountingScreen extends StatefulWidget {
  const CountingScreen({super.key});

  @override
  State<CountingScreen> createState() => _CountingScreenState();
}

class _CountingScreenState extends State<CountingScreen> {
  int _stars = 0;
  int _currentTaskIndex = 0;
  bool _showSuccess = false;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
    VoiceManager.instance.speak('Сосчитай предметы и выбери правильную цифру');
  }

  static final _countingTasks = [
    {'number': 3, 'items': '🍎 🍎 🍎', 'voice': 'Три яблока'},
    {'number': 4, 'items': '⭐ ⭐ ⭐ ⭐', 'voice': 'Четыре звезды'},
    {'number': 2, 'items': '🌈 🌈', 'voice': 'Две радуги'},
    {'number': 5, 'items': '🌟 🌟 🌟 🌟 🌟', 'voice': 'Пять звёзд'},
    {'number': 1, 'items': '🎈', 'voice': 'Одна воздушная шарик'},
  ];

  int get _currentNumber => _countingTasks[_currentTaskIndex]['number'] as int;
  String get _currentItems => _countingTasks[_currentTaskIndex]['items'] as String;
  String get _currentVoice => _countingTasks[_currentTaskIndex]['voice'] as String;

  void _checkAnswer(int selectedNumber) {
    if (selectedNumber == _currentNumber) {
      setState(() {
        _showSuccess = true;
        _stars++;
        SaveManager.instance.addStars(1);
      });
      VoiceManager.instance.speak('Молодец! Правильно! $_currentNumber');
    } else {
      VoiceManager.instance.speak('Попробуй ещё раз');
    }
  }

  void _nextTask() {
    setState(() {
      _showSuccess = false;
      _currentTaskIndex = (_currentTaskIndex + 1) % _countingTasks.length;
    });
    VoiceManager.instance.speak(_currentVoice);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GameAppBar(title: 'Счёт'),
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
                          'Весёлый счёт до 10',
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
                          'Сосчитай предметы и выбери правильную цифру',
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
                                VoiceManager.instance.speak(_currentVoice);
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
                    // Карточка с предметами
                    Container(
                      width: double.infinity,
                      height: 150,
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
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _currentItems,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Вопрос
                    Text(
                      'Сколько здесь предметов?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E5A8E),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Кнопки с цифрами
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(3, (index) {
                            final number = index + 1;
                            return GestureDetector(
                              onTap: () => _checkAnswer(number),
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFFDDF4E5),
                                      Color(0xFFB3E0CC),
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
                                    '$number',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF1E5A8E),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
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