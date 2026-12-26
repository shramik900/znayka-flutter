import 'package:flutter/material.dart';
import '../../widgets/game_app_bar.dart';
import '../../widgets/pixar_sky_background.dart';
import '../../widgets/pixar_3d_card.dart';
import '../../widgets/pixar_3d_button.dart';
import '../../core/services/voice_manager.dart';
import '../../core/services/save_manager.dart';
import 'writing_screen.dart';
import 'counting_screen.dart';
import 'alphabet_screen.dart';
import 'colors_screen.dart';
import 'logic_screen.dart';
import 'puzzles_screen.dart';

class PreschoolScreen extends StatefulWidget {
  const PreschoolScreen({super.key});

  @override
  State<PreschoolScreen> createState() => _PreschoolScreenState();
}

class _PreschoolScreenState extends State<PreschoolScreen> {
  int _age = 1;
  int _stars = 0;
  bool _showVoiceButton = true;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
  }

  static final _ages = ['2–3', '3–4', '4–5', '5–7 лет'];
  static final _activities = <_Activity>[
    _Activity(
      'Волшебные прописи',
      '✏️',
      Color(0xFFFFE7A8),
      'Научись писать буквы и цифры!',
      WritingScreen(),
    ),
    _Activity(
      'Весёлый счёт до 10',
      '🔢',
      Color(0xFFDDF4E5),
      'Считай предметы и числа!',
      CountingScreen(),
    ),
    _Activity(
      'Говорящая Азбука',
      '🔤',
      Color(0xFFE9DFFF),
      'Буквы, звуки и первые слова!',
      AlphabetScreen(),
    ),
    _Activity(
      'Цвета и фигуры',
      '🎨',
      Color(0xFFFFE1E5),
      'Учим цвета и формы!',
      ColorsScreen(),
    ),
    _Activity(
      'Логика и Найди лишнее',
      '🧩',
      Color(0xFFF0E6FF),
      'Развиваем логическое мышление!',
      LogicScreen(),
    ),
    _Activity(
      'Собери картинку (Пазл)',
      '🧩',
      Color(0xFFFFF4E6),
      'Собери картинку из частей!',
      PuzzlesScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GameAppBar(),
      body: PixarSkyBackground(
        child: Column(
          children: [
            // Верхняя 3D-шапка с маскотом, счётчиком звёзд и кнопкой озвучки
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
                  BoxShadow(
                    color: Colors.white,
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Маскот
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      width: 80,
                      height: 80,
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
                          'Привет, малыш!',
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
                          'Выбери игру и начни играть!',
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
                            if (_showVoiceButton) ...[
                              const SizedBox(width: 16),
                              GestureDetector(
                                onTap: () {
                                  VoiceManager.instance.speak('Привет, малыш! Выбери игру!');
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
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Ряд выбора возраста
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Выбери возраст',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1E5A8E),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(_ages.length, (index) {
                      final isSelected = _age == index;
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() => _age = index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.elasticOut,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: isSelected
                                    ? LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF9AD9FF),
                                          Color(0xFF2B8CFF),
                                          Color(0xFF0D5CE5),
                                        ],
                                      )
                                    : LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Colors.white.withValues(alpha: 0.9),
                                          Colors.white.withValues(alpha: 0.7),
                                        ],
                                      ),
                                border: Border.all(
                                  color: isSelected ? Colors.white : Color(0xFFD6E0ED),
                                  width: isSelected ? 3 : 2,
                                ),
                                boxShadow: isSelected ? [
                                  BoxShadow(
                                    color: Color(0xFF0D5CE5).withValues(alpha: 0.4),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ] : null,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                child: Text(
                                  _ages[index],
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected ? Colors.white : Color(0xFF1E5A8E),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Сетка из 6 крупных глянцевых 3D-плиток
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: _activities.length,
                  itemBuilder: (context, index) {
                    final activity = _activities[index];
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => activity.screen),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [activity.color, activity.color.withValues(alpha: 0.8)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF0D5CE5).withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                              child: Text(
                                activity.emoji,
                                style: TextStyle(fontSize: 32),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                activity.title,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E5A8E),
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Подпись
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Короткие развивающие занятия с голосовыми подсказками. Занимайся вместе с ребёнком!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5A7A9A).withValues(alpha: 0.8),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _Activity {
  const _Activity(this.title, this.emoji, this.color, this.description, this.screen);
  final String title;
  final String emoji;
  final Color color;
  final String description;
  final Widget screen;
}