import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/services/save_manager.dart';
import '../../widgets/game_app_bar.dart';
import '../../widgets/pixar_sky_background.dart';

class ColorsScreen extends StatefulWidget {
  const ColorsScreen({super.key});

  @override
  State<ColorsScreen> createState() => _ColorsScreenState();
}

class _ColorsScreenState extends State<ColorsScreen> {
  int _stars = 0;
  int _currentTaskIndex = 0;
  bool _showSuccess = false;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
    VoiceManager.instance.speak('Найди цвет или фигуру!');
  }

  static final _colors = [
    {'name': 'Красный', 'color': Color(0xFFFF4444), 'voice': 'Красный цвет'},
    {'name': 'Синий', 'color': Color(0xFF4444FF), 'voice': 'Синий цвет'},
    {'name': 'Зелёный', 'color': Color(0xFF44FF44), 'voice': 'Зелёный цвет'},
    {'name': 'Жёлтый', 'color': Color(0xFFFFFF44), 'voice': 'Жёлтый цвет'},
    {'name': 'Оранжевый', 'color': Color(0xFFFF8844), 'voice': 'Оранжевый цвет'},
    {'name': 'Фиолетовый', 'color': Color(0xFF8844FF), 'voice': 'Фиолетовый цвет'},
  ];

  static final _shapes = [
    {'name': 'Круг', 'shape': '⭕', 'voice': 'Круг'},
    {'name': 'Квадрат', 'shape': '⬜', 'voice': 'Квадрат'},
    {'name': 'Треугольник', 'shape': '🔺', 'voice': 'Треугольник'},
    {'name': 'Звезда', 'shape': '⭐', 'voice': 'Звезда'},
    {'name': 'Сердце', 'shape': '❤️', 'voice': 'Сердце'},
    {'name': 'Луна', 'shape': '🌙', 'voice': 'Луна'},
  ];

  String get _currentCategory => _currentTaskIndex < 3 ? 'Цвета' : 'Фигуры';
  List<Map<String, dynamic>> get _currentItems => _currentTaskIndex < 3 ? _colors : _shapes;

  void _checkAnswer(int selectedIndex) {
    setState(() {
      _showSuccess = true;
      _stars++;
      SaveManager.instance.addStars(1);
    });
    
    if (_currentTaskIndex < 3) {
      VoiceManager.instance.speak('Молодец! ${_colors[selectedIndex]['name']}');
    } else {
      VoiceManager.instance.speak('Молодец! ${_shapes[selectedIndex]['name']}');
    }
  }

  void _nextTask() {
    setState(() {
      _showSuccess = false;
      _currentTaskIndex = (_currentTaskIndex + 1) % 6;
    });
    
    if (_currentTaskIndex < 3) {
      VoiceManager.instance.speak('Найди цвет: ${_colors[_currentTaskIndex]['name']}');
    } else {
      VoiceManager.instance.speak('Найди фигуру: ${_shapes[_currentTaskIndex - 3]['name']}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GameAppBar(title: 'Цвета'),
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
                          'Цвета и фигуры',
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
                          'Учим цвета и формы!',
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
                                if (_currentTaskIndex < 3) {
                                  VoiceManager.instance.speak('Найди цвет: ${_colors[_currentTaskIndex]['name']}');
                                } else {
                                  VoiceManager.instance.speak('Найди фигуру: ${_shapes[_currentTaskIndex - 3]['name']}');
                                }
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
                    // Вопрос
                    Container(
                      width: double.infinity,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFFFE1E5),
                            Color(0xFFFFB3C1),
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
                          _currentTaskIndex < 3 
                              ? 'Найди цвет: ${_colors[_currentTaskIndex]['name']}'
                              : 'Найди фигуру: ${_shapes[_currentTaskIndex - 3]['name']}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E5A8E),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Крупные кнопки выбора
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1.2,
                          ),
                          itemCount: 4,
                          itemBuilder: (context, index) {
                            final isCorrect = _currentTaskIndex < 3 
                                ? index == _currentTaskIndex
                                : index == _currentTaskIndex - 3;
                            
                            final item = _currentItems[index];
                            
                            return GestureDetector(
                              onTap: () => _checkAnswer(index),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: _currentTaskIndex < 3
                                        ? [item['color'], item['color'].withValues(alpha: 0.8)]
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
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (_currentTaskIndex >= 3)
                                        Text(
                                          item['shape'],
                                          style: TextStyle(
                                            fontSize: 32,
                                          ),
                                        ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item['name'],
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: _currentTaskIndex < 3 
                                              ? Colors.white
                                              : Color(0xFF1E5A8E),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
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