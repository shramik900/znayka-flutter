import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../../core/services/voice_manager.dart';
import '../../core/services/save_manager.dart';
import '../../widgets/game_app_bar.dart';
import '../../widgets/pixar_sky_background.dart';

class WritingScreen extends StatefulWidget {
  const WritingScreen({super.key});

  @override
  State<WritingScreen> createState() => _WritingScreenState();
}

class _WritingScreenState extends State<WritingScreen> {
  int _stars = 0;
  String _currentLetter = 'А';
  final List<Offset> _points = [];
  bool _isDrawing = false;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
    VoiceManager.instance.speak('Напиши букву $_currentLetter');
  }

  static final _letters = ['А', 'О', 'М', 'С', '1', '2', '3', '4', '5'];

  void _startDrawing(DragDownDetails details) {
    setState(() {
      _isDrawing = true;
      _points.clear();
      _points.add(details.localPosition);
    });
  }

  void _draw(DragUpdateDetails details) {
    if (!_isDrawing) return;
    setState(() {
      _points.add(details.localPosition);
    });
  }

  void _stopDrawing() {
    setState(() {
      _isDrawing = false;
    });
  }

  void _clearCanvas() {
    setState(() {
      _points.clear();
    });
    VoiceManager.instance.speak('Стереть всё');
  }

  void _nextLetter() {
    setState(() {
      final currentIndex = _letters.indexOf(_currentLetter);
      if (currentIndex < _letters.length - 1) {
        _currentLetter = _letters[currentIndex + 1];
      } else {
        _currentLetter = _letters[0];
      }
      _points.clear();
      _stars++;
      SaveManager.instance.addStars(1);
    });
    VoiceManager.instance.speak('Молодец! Ты написал букву $_currentLetter');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GameAppBar(title: 'Прописи'),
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
                          'Волшебные прописи',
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
                          'Напиши букву: $_currentLetter',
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
                                VoiceManager.instance.speak('Напиши букву $_currentLetter');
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
                    // Пример буквы
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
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
                        child: Text(
                          _currentLetter,
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1E5A8E),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Холст для письма
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.9),
                              Colors.white.withValues(alpha: 0.7),
                            ],
                          ),
                          border: Border.all(
                            color: Color(0xFFD6E0ED),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF0D5CE5).withValues(alpha: 0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: GestureDetector(
                          onPanDown: _startDrawing,
                          onPanUpdate: _draw,
                          onPanEnd: (_) => _stopDrawing,
                          child: CustomPaint(
                            painter: _DrawingPainter(_points),
                            child: Center(
                              child: Text(
                                'Проведи пальцем по экрану, чтобы написать букву',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF5A7A9A),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Кнопки управления
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: _clearCanvas,
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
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
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  'Стереть',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E5A8E),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: _nextLetter,
                            child: Container(
                              height: 50,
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
                        ),
                      ],
                    ),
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

class _DrawingPainter extends CustomPainter {
  final List<Offset> points;

  _DrawingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    
    final paint = Paint()
      ..color = Color(0xFF2B8CFF)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    
    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);
    
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_DrawingPainter oldDelegate) => oldDelegate.points != points;
}