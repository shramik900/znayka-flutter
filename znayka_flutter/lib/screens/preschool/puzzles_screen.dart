import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/services/save_manager.dart';
import '../../widgets/game_app_bar.dart';
import '../../widgets/pixar_sky_background.dart';

class PuzzlesScreen extends StatefulWidget {
  const PuzzlesScreen({super.key});

  @override
  State<PuzzlesScreen> createState() => _PuzzlesScreenState();
}

class _PuzzlesScreenState extends State<PuzzlesScreen> {
  int _stars = 0;
  int _currentPuzzleIndex = 0;
  bool _isComplete = false;
  List<int> _puzzleOrder = [];
  List<int> _correctOrder = [];

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
    _initPuzzle();
    VoiceManager.instance.speak('Собери картинку из частей!');
  }

  void _initPuzzle() {
    setState(() {
      _isComplete = false;
      // Создаем случайный порядок для пазла
      _correctOrder = List.generate(4, (index) => index);
      _puzzleOrder = List.from(_correctOrder);
      _puzzleOrder.shuffle();
    });
  }

  void _movePiece(int fromIndex, int toIndex) {
    if (_isComplete) return;
    
    setState(() {
      final temp = _puzzleOrder[fromIndex];
      _puzzleOrder[fromIndex] = _puzzleOrder[toIndex];
      _puzzleOrder[toIndex] = temp;
      
      // Проверяем, решен ли пазл
      _isComplete = List.generate(4, (index) => _puzzleOrder[index] == _correctOrder[index])
          .every((match) => match);
      
      if (_isComplete) {
        _stars++;
        SaveManager.instance.addStars(1);
        VoiceManager.instance.speak('Молодец! Ты собрал картинку!');
      }
    });
  }

  void _nextPuzzle() {
    setState(() {
      _currentPuzzleIndex = (_currentPuzzleIndex + 1) % 3;
      _initPuzzle();
    });
    VoiceManager.instance.speak('Собери новую картинку!');
  }

  String _getPuzzleEmoji() {
    switch (_currentPuzzleIndex) {
      case 0:
        return '🌟';
      case 1:
        return '🐶';
      case 2:
        return '🌈';
      default:
        return '🌟';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GameAppBar(title: 'Пазлы'),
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
                          'Собери картинку (Пазл)',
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
                          'Собери картинку из частей!',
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
                                VoiceManager.instance.speak('Собери картинку из частей!');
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
                    // Заголовок
                    Container(
                      width: double.infinity,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFFFF4E6),
                            Color(0xFFFFE0CC),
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
                          'Пазл 2×2',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E5A8E),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Пазл
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        child: GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1,
                          ),
                          itemCount: 4,
                          itemBuilder: (context, index) {
                            final pieceIndex = _puzzleOrder[index];
                            final isCorrectPosition = pieceIndex == _correctOrder[index];
                            
                            return GestureDetector(
                              onTap: () {
                                // Находим соседний пустой слот для перемещения
                                final emptyIndex = _puzzleOrder.indexOf(4); // 4 - пустой слот
                                if (_isAdjacent(index, emptyIndex)) {
                                  _movePiece(index, emptyIndex);
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: isCorrectPosition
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
                                  child: pieceIndex == 4
                                      ? Icon(
                                          Icons.help_outline,
                                          color: Colors.white.withValues(alpha: 0.5),
                                          size: 32,
                                        )
                                      : Text(
                                          _getPuzzleEmoji(),
                                          style: TextStyle(
                                            fontSize: 48,
                                          ),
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
                      onTap: _nextPuzzle,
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

  bool _isAdjacent(int index1, int index2) {
    final row1 = index1 ~/ 2;
    final col1 = index1 % 2;
    final row2 = index2 ~/ 2;
    final col2 = index2 % 2;
    
    return (row1 == row2 && (col1 - col2).abs() == 1) ||
           (col1 == col2 && (row1 - row2).abs() == 1);
  }
}