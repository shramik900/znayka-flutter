import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/services/save_manager.dart';
import '../../widgets/game_app_bar.dart';
import '../../widgets/pixar_sky_background.dart';

class AlphabetScreen extends StatefulWidget {
  const AlphabetScreen({super.key});

  @override
  State<AlphabetScreen> createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends State<AlphabetScreen> {
  int _stars = 0;
  String _selectedCategory = 'Буквы';

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
    VoiceManager.instance.speak('Буквы, звуки и первые слова!');
  }

  static final _categories = {
    'Буквы': [
      {'letter': 'А', 'word': 'Аист', 'sound': 'А'},
      {'letter': 'Б', 'word': 'Буква', 'sound': 'Б'},
      {'letter': 'В', 'word': 'Волк', 'sound': 'В'},
      {'letter': 'Г', 'word': 'Гриб', 'sound': 'Г'},
      {'letter': 'Д', 'word': 'Дом', 'sound': 'Д'},
    ],
    'Слоги': [
      {'letter': 'МА', 'word': 'Мама', 'sound': 'МА'},
      {'letter': 'МО', 'word': 'Молот', 'sound': 'МО'},
      {'letter': 'МУ', 'word': 'Муха', 'sound': 'МУ'},
      {'letter': 'ТА', 'word': 'Таня', 'sound': 'ТА'},
      {'letter': 'ТО', 'word': 'Топор', 'sound': 'ТО'},
    ],
  };

  List<Map<String, dynamic>> get _currentItems => _categories[_selectedCategory] ?? [];

  void _speakLetter(Map<String, dynamic> item) {
    VoiceManager.instance.speak('${item['sound']}, ${item['word']}');
  }

  void _switchCategory() {
    setState(() {
      _selectedCategory = _selectedCategory == 'Буквы' ? 'Слоги' : 'Буквы';
    });
    VoiceManager.instance.speak('$_selectedCategory');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GameAppBar(),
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
                          'Говорящая Азбука',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1E5A8E),
                            shadows: [
                              Shadow(
                                color: Colors.white,
                                offset: Offset(0, 1),
                                blurRadius: 4.0,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Буквы, звуки и первые слова!',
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
                                VoiceManager.instance.speak('$_selectedCategory');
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
            // Переключатель категорий
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _switchCategory,
                      child: Container(
                        height: 50,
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
                            '$_selectedCategory',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E5A8E),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: _currentItems.length,
                  itemBuilder: (context, index) {
                    final item = _currentItems[index];
                    return GestureDetector(
                      onTap: () => _speakLetter(item),
                      child: Container(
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
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item['letter'],
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1E5A8E),
                              ),
                            ),
                            const SizedBox(height: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item['word'],
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2E7BC6),
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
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
          ],
        ),
      ),
    );
  }
}