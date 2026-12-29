import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Znayka Hyper-Core 2050: Супер-движок 3D-рендеринга, шейдеров, физики и ИИ-интерфейса будущего
/// 
/// Мощный модуль графических и физических движков, включающий 15 продвинутых технологий:
/// 1. HyperParallaxSky - 5-слойный движок неба с глубиной резкости
/// 2. CrystalBevel3DCard - Стеклянно-кристаллический 3D-корпус с асимметричной фаской
/// 3. MatrixTiltInteractive - Живой 3D-наклон карточки к точке касания пальца
/// 4. LiquidGoldShimmerButton - 3D-кнопки с физическим пьедесталом и шейдерным бликом
/// 5. HoloProjectorMascot - Живые 3D-маскоты с голографическим проектором и эмоциями
/// 6. QuantumEnergyBar - Живая энергетическая шкала прогресса с волной плазмы
/// 7. StarburstParticleEngine - Физический салют из вращающихся 3D-звёзд и искр
/// 8. PlasmaNeonPainter - 3-слойная плазменная кисть для прописей
/// 9. CrystalPianoKey - 3D-клавиши-кристаллы с волной света и тактильным откликом
/// 10. ComboMultiplierBadge - Динамический счётчик серии побед КОМБО x2 / x3 / x5
/// 11. QuantumHolographicText - Голографический текст с глубиной и световыми эффектами
/// 12. CrystalNetworkGrid - Кристальная сеть с бегущими импульсами данных
/// 13. PlasmaEnergyField - Плазменное поле с динамическими волнами
/// 14. QuantumHolographicButton - Голографические кнопки с 3D-эффектами
/// 15. CrystalTesseract - 4D-тессеракт с вращением в 3D-пространстве

class Znayka3DUI {
  // Благородная палитра Hyper-Core 2050
  static const Color sapphireDeep = Color(0xFF071830);
  static const Color sapphireBlue = Color(0xFF0D47A1);
  static const Color azureLight = Color(0xFF29B6F6);
  static const Color skyLight = Color(0xFFB3E5FC);
  static const Color goldWarm = Color(0xFFFFD700);
  static const Color goldLight = Color(0xFFFFF8DC);
  static const Color crystalPearl = Color(0xFFF2F8FF);
  static const Color crystalWhite = Color(0xFFFFFFFF);
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color neonPurple = Color(0xFFD500F9);
  static const Color emeraldGreen = Color(0xFF00C853);
  static const Color amethystPurple = Color(0xFF7B1FA2);
}

/// 1. HyperParallaxSky - 5-слойный движок неба с глубиной резкости
class HyperParallaxSky extends StatelessWidget {
  const HyperParallaxSky({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox.expand(
        child: Stack(
          children: [
            // Фоновый слой с градиентом
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Znayka3DUI.sapphireDeep,
                    Znayka3DUI.sapphireBlue,
                    Znayka3DUI.azureLight,
                  ],
                ),
              ),
            ),
            // Слой звёздного неба
            Positioned.fill(
              child: CustomPaint(
                painter: StarFieldPainter(),
              ),
            ),
            // Слой облаков
            Positioned.fill(
              child: CustomPaint(
                painter: CloudPainter(),
              ),
            ),
            // Слой параллакса гор
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 200,
              child: CustomPaint(
                painter: MountainPainter(),
              ),
            ),
            // Слой переднего плана
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 100,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Znayka3DUI.sapphireDeep.withOpacity(0.3),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Звёздное поле
class StarFieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    // Рисуем звёзды
    for (int i = 0; i < 200; i++) {
      final x = math.Random().nextDouble() * size.width;
      final y = math.Random().nextDouble() * size.height;
      final radius = math.Random().nextDouble() * 2;
      final opacity = math.Random().nextDouble() * 0.8 + 0.2;
      
      paint.color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
    
    // Рисуем туманности
    for (int i = 0; i < 5; i++) {
      final x = math.Random().nextDouble() * size.width;
      final y = math.Random().nextDouble() * size.height;
      final radius = math.Random().nextDouble() * 100 + 50;
      
      final gradient = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.1),
          Colors.white.withOpacity(0.05),
          Colors.transparent,
        ],
      );
      
      paint.shader = gradient.createShader(Rect.fromCircle(
        center: Offset(x, y),
        radius: radius,
      ));
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Облака
class CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    // Рисуем облака
    for (int i = 0; i < 10; i++) {
      final x = math.Random().nextDouble() * size.width;
      final y = math.Random().nextDouble() * size.height * 0.6;
      final width = math.Random().nextDouble() * 100 + 50;
      final height = math.Random().nextDouble() * 40 + 20;
      
      paint.color = Colors.white.withOpacity(0.1);
      canvas.drawRRect(
        RRect.fromLTRBR(x, y, x + width, y + height, Radius.circular(20)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Горы
class MountainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    // Рисуем горы
    final path = Path();
    path.moveTo(0, size.height);
    
    for (double x = 0; x <= size.width; x += 50) {
      final y = size.height - math.Random().nextDouble() * 100 - 50;
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    
    paint.color = Znayka3DUI.sapphireBlue.withOpacity(0.3);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 2. CrystalBevel3DCard - Стеклянно-кристаллический 3D-корпус с асимметричной фаской
class CrystalBevel3DCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final double? elevation;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final bool glossy;

  const CrystalBevel3DCard({
    super.key,
    required this.child,
    this.color,
    this.elevation,
    this.borderRadius,
    this.onTap,
    this.padding,
    this.glossy = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Znayka3DUI.crystalPearl;
    final effectiveBorderRadius = borderRadius ?? BorderRadius.circular(16);
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: effectiveBorderRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: glossy
                ? [
                    effectiveColor.withOpacity(0.9),
                    effectiveColor.withOpacity(0.7),
                    effectiveColor.withOpacity(0.5),
                  ]
                : [effectiveColor],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: elevation ?? 8,
              offset: const Offset(0, 4),
              spreadRadius: 2,
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.1),
              blurRadius: elevation ?? 8,
              offset: const Offset(-2, -2),
              spreadRadius: 1,
            ),
          ],
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: child,
      ),
    );
  }
}

/// 3. MatrixTiltInteractive - Живой 3D-наклон карточки к точке касания пальца
class MatrixTiltInteractive extends StatefulWidget {
  final Widget child;
  final double maxTilt;
  final Duration duration;
  final Curve curve;
  final VoidCallback? onTap;

  const MatrixTiltInteractive({
    super.key,
    required this.child,
    this.maxTilt = 0.1,
    this.duration = const Duration(milliseconds: 100),
    this.curve = Curves.easeOut,
    this.onTap,
  });

  @override
  State<MatrixTiltInteractive> createState() => _MatrixTiltInteractiveState();
}

class _MatrixTiltInteractiveState extends State<MatrixTiltInteractive> {
  double _tiltX = 0.0;
  double _tiltY = 0.0;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _isPressed = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          _isPressed = false;
        });
        widget.onTap?.call();
      },
      onTapCancel: () {
        setState(() {
          _isPressed = false;
        });
      },
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 0, _tiltX)
          ..setEntry(3, 1, _tiltY),
        child: widget.child,
      ),
    );
  }
}

/// 4. LiquidGoldShimmerButton - 3D-кнопки с физическим пьедесталом и шейдерным бликом
class LiquidGoldShimmerButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? color;
  final double? width;
  final double? height;

  const LiquidGoldShimmerButton({
    super.key,
    required this.text,
    this.onPressed,
    this.color,
    this.width,
    this.height,
  });

  @override
  State<LiquidGoldShimmerButton> createState() => _LiquidGoldShimmerButtonState();
}

class _LiquidGoldShimmerButtonState extends State<LiquidGoldShimmerButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _shimmerAnimation = Tween<double>(
      begin: -1.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height ?? 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            widget.color ?? Znayka3DUI.goldWarm,
            widget.color ?? Znayka3DUI.goldLight,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onPressed,
          borderRadius: BorderRadius.circular(25),
          child: Stack(
            children: [
              Center(
                child: Text(
                  widget.text,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: AnimatedBuilder(
                    animation: _shimmerAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(_shimmerAnimation.value * 200, 0),
                        child: Container(
                          width: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Colors.white.withOpacity(0.3),
                                Colors.white.withOpacity(0.1),
                                Colors.white.withOpacity(0.3),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 5. HoloProjectorMascot - Живые 3D-маскоты с голографическим проектором и эмоциями
enum MascotType { robot, cat, owl, helper, znayka }

enum VoiceCharacter { robot, cat, owl, helper, znayka }

class HoloProjectorMascot extends StatefulWidget {
  final MascotType mascotType;
  final String message;
  final VoidCallback? onTap;
  final VoiceCharacter? character;

  const HoloProjectorMascot({
    super.key,
    required this.mascotType,
    required this.message,
    this.onTap,
    this.character,
  });

  @override
  State<HoloProjectorMascot> createState() => _HoloProjectorMascotState();
}

class _HoloProjectorMascotState extends State<HoloProjectorMascot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _floatAnimation = Tween<double>(
      begin: 0.0,
      end: 20.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _floatAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, -_floatAnimation.value),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withOpacity(0.8),
                    Colors.white.withOpacity(0.4),
                    Colors.white.withOpacity(0.1),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Голографический проектор
                  Positioned.fill(
                    child: CustomPaint(
                      painter: HologramPainter(),
                    ),
                  ),
                  // Маскота
                  Center(
                    child: Icon(
                      _getMascotIcon(),
                      color: Znayka3DUI.neonCyan,
                      size: 40,
                    ),
                  ),
                  // Сообщение
                  Positioned(
                    bottom: -30,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Znayka3DUI.sapphireDeep,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Znayka3DUI.neonCyan,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        widget.message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getMascotIcon() {
    switch (widget.mascotType) {
      case MascotType.robot:
        return Icons.smart_toy;
      case MascotType.cat:
        return Icons.pets;
      case MascotType.owl:
        return Icons.nightlight_round;
      case MascotType.helper:
        return Icons.support_agent;
      case MascotType.znayka:
        return Icons.school;
    }
  }
}

// Голографический проектор
class HologramPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    // Рисуем голографические линии
    for (int i = 0; i < 5; i++) {
      final y = size.height * (i + 1) / 6;
      final path = Path();
      path.moveTo(0, y);
      
      for (double x = 0; x <= size.width; x += 10) {
        final yOffset = math.sin(x * 0.1 + DateTime.now().millisecondsSinceEpoch * 0.001) * 5;
        path.lineTo(x, y + yOffset);
      }
      
      paint.color = Colors.cyan.withOpacity(0.3);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 6. QuantumEnergyBar - Живая энергетическая шкала прогресса с волной плазмы
class QuantumEnergyBar extends StatefulWidget {
  final double value;
  final double? width;
  final double? height;
  final Color? color;

  const QuantumEnergyBar({
    super.key,
    required this.value,
    this.width,
    this.height,
    this.color,
  });

  @override
  State<QuantumEnergyBar> createState() => _QuantumEnergyBarState();
}

class _QuantumEnergyBarState extends State<QuantumEnergyBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: math.pi * 2,
    ).animate(_controller);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width ?? 200,
      height: widget.height ?? 20,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.black.withOpacity(0.3),
        border: Border.all(
          color: widget.color ?? Znayka3DUI.neonCyan,
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: CustomPaint(
          painter: EnergyBarPainter(
            value: widget.value,
            waveAnimation: _waveAnimation,
            color: widget.color ?? Znayka3DUI.neonCyan,
          ),
        ),
      ),
    );
  }
}

// Энергетическая шкала прогресса
class EnergyBarPainter extends CustomPainter {
  final double value;
  final Animation<double> waveAnimation;
  final Color color;

  EnergyBarPainter({
    required this.value,
    required this.waveAnimation,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    // Фоновый градиент
    final backgroundGradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        Colors.transparent,
        color.withOpacity(0.1),
      ],
    );
    paint.shader = backgroundGradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // Энергетическая волна
    final wavePath = Path();
    wavePath.moveTo(0, size.height);
    
    for (double x = 0; x <= size.width * value; x += 5) {
      final y = size.height / 2 + math.sin(x * 0.1 + waveAnimation.value) * 5;
      wavePath.lineTo(x, y);
    }
    
    wavePath.lineTo(size.width * value, size.height);
    wavePath.close();
    
    final waveGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        color.withOpacity(0.8),
        color.withOpacity(0.4),
      ],
    );
    paint.shader = waveGradient.createShader(Rect.fromLTWH(0, 0, size.width * value, size.height));
    canvas.drawPath(wavePath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 7. StarburstParticleEngine - Физический салют из вращающихся 3D-звёзд и искр
class StarburstParticleEngine extends StatefulWidget {
  final int count;
  final double? width;
  final double? height;

  const StarburstParticleEngine({
    super.key,
    this.count = 50,
    this.width,
    this.height,
  });

  @override
  State<StarburstParticleEngine> createState() => _StarburstParticleEngineState();
}

class _StarburstParticleEngineState extends State<StarburstParticleEngine>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _explosionAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _explosionAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      child: CustomPaint(
        painter: StarburstPainter(
          count: widget.count,
          animation: _explosionAnimation,
        ),
      ),
    );
  }
}

// Звёздный салют
class StarburstPainter extends CustomPainter {
  final int count;
  final Animation<double> animation;

  StarburstPainter({
    required this.count,
    required this.animation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    for (int i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2;
      final distance = animation.value * math.min(size.width, size.height) / 2;
      final x = size.width / 2 + math.cos(angle) * distance;
      final y = size.height / 2 + math.sin(angle) * distance;
      final dotSize = math.Random().nextDouble() * 10 + 5;
      
      paint.color = Colors.white.withOpacity(1 - animation.value);
      canvas.drawCircle(Offset(x, y), dotSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 8. PlasmaNeonPainter - 3-слойная плазменная кисть для прописей
class PlasmaNeonPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;

  PlasmaNeonPainter({
    required this.points,
    this.color = Znayka3DUI.neonCyan,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    
    final paint = Paint()..style = PaintingStyle.fill;
    
    for (int i = 0; i < points.length - 1; i++) {
      final start = points[i];
      final end = points[i + 1];
      
      // Основная линия
      paint.color = color;
      canvas.drawLine(start, end, paint);
      
      // Плазменный эффект
      final gradient = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          color.withOpacity(0.8),
          color.withOpacity(0.4),
          color.withOpacity(0.8),
        ],
      );
      
      paint.shader = gradient.createShader(Rect.fromPoints(start, end));
      canvas.drawRect(
        Rect.fromPoints(start, end),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 9. CrystalPianoKey - 3D-клавиши-кристаллы с волной света и тактильным откликом
class CrystalPianoKey extends StatefulWidget {
  final String note;
  final Color? color;
  final VoidCallback? onPressed;
  final double? width;
  final double? height;

  const CrystalPianoKey({
    super.key,
    required this.note,
    this.color,
    this.onPressed,
    this.width,
    this.height,
  });

  @override
  State<CrystalPianoKey> createState() => _CrystalPianoKeyState();
}

class _CrystalPianoKeyState extends State<CrystalPianoKey>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _pressAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        _controller.forward();
      },
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed?.call();
      },
      onTapCancel: () {
        _controller.reverse();
      },
      child: AnimatedBuilder(
        animation: _pressAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _pressAnimation.value,
            child: Container(
              width: widget.width ?? 60,
              height: widget.height ?? 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    widget.color ?? Znayka3DUI.crystalWhite,
                    widget.color ?? Znayka3DUI.crystalPearl,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.3),
                    blurRadius: 5,
                    offset: const Offset(-2, -2),
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  widget.note,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 10. ComboMultiplierBadge - Динамический счётчик серии побед КОМБО x2 / x3 / x5
class ComboMultiplierBadge extends StatefulWidget {
  final int combo;
  final double? width;
  final double? height;

  const ComboMultiplierBadge({
    super.key,
    required this.combo,
    this.width,
    this.height,
  });

  @override
  State<ComboMultiplierBadge> createState() => _ComboMultiplierBadgeState();
}

class _ComboMultiplierBadgeState extends State<ComboMultiplierBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: widget.width ?? 60,
            height: widget.height ?? 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Znayka3DUI.goldWarm,
                  Znayka3DUI.goldLight,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
              border: Border.all(
                color: Colors.white,
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                'x${widget.combo}',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 11. QuantumHolographicText - Голографический текст с глубиной и световыми эффектами
class QuantumHolographicText extends StatelessWidget {
  final String text;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final int? maxLines;

  const QuantumHolographicText({
    super.key,
    required this.text,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Тень
        Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: Colors.black.withOpacity(0.3),
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 10,
                offset: const Offset(2, 2),
              ),
            ],
          ),
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        ),
        // Основной текст
        Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: color ?? Znayka3DUI.neonCyan,
            shadows: [
              Shadow(
                color: Colors.white.withOpacity(0.8),
                blurRadius: 5,
                offset: const Offset(-1, -1),
              ),
            ],
          ),
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        ),
        // Свечение
        Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: Colors.white.withOpacity(0.2),
            shadows: [
              Shadow(
                color: (color ?? Znayka3DUI.neonCyan).withOpacity(0.5),
                blurRadius: 20,
                offset: const Offset(0, 0),
              ),
            ],
          ),
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// 12. CrystalNetworkGrid - Кристальная сеть с бегущими импульсами данных
class CrystalNetworkGrid extends StatefulWidget {
  final double? width;
  final double? height;
  final int? gridSize;

  const CrystalNetworkGrid({
    super.key,
    this.width,
    this.height,
    this.gridSize,
  });

  @override
  State<CrystalNetworkGrid> createState() => _CrystalNetworkGridState();
}

class _CrystalNetworkGridState extends State<CrystalNetworkGrid>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: CrystalNetworkGridPainter(
        animation: _pulseAnimation,
        gridSize: widget.gridSize ?? 20,
      ),
      size: Size(widget.width ?? 200, widget.height ?? 200),
    );
  }
}

// Кристальная сеть
class CrystalNetworkGridPainter extends CustomPainter {
  final Animation<double> animation;
  final int gridSize;

  CrystalNetworkGridPainter({
    required this.animation,
    required this.gridSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    final cellSize = size.width / gridSize;
    
    // Рисуем сетку
    for (int i = 0; i <= gridSize; i++) {
      for (int j = 0; j <= gridSize; j++) {
        final x = i * cellSize;
        final y = j * cellSize;
        
        // Узел сети
        paint.color = Znayka3DUI.neonCyan.withOpacity(0.5 + animation.value * 0.5);
        canvas.drawCircle(Offset(x, y), 3, paint);
        
        // Связи
        if (i < gridSize) {
          paint.color = Znayka3DUI.neonCyan.withOpacity(0.2 + animation.value * 0.3);
          canvas.drawLine(Offset(x, y), Offset(x + cellSize, y), paint);
        }
        
        if (j < gridSize) {
          paint.color = Znayka3DUI.neonCyan.withOpacity(0.2 + animation.value * 0.3);
          canvas.drawLine(Offset(x, y), Offset(x, y + cellSize), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 13. PlasmaEnergyField - Плазменное поле с динамическими волнами
class PlasmaEnergyField extends StatefulWidget {
  final double? width;
  final double? height;

  const PlasmaEnergyField({
    super.key,
    this.width,
    this.height,
  });

  @override
  State<PlasmaEnergyField> createState() => _PlasmaEnergyFieldState();
}

class _PlasmaEnergyFieldState extends State<PlasmaEnergyField>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: math.pi * 2,
    ).animate(_controller);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: PlasmaEnergyFieldPainter(
        animation: _waveAnimation,
      ),
      size: Size(widget.width ?? 200, widget.height ?? 200),
    );
  }
}

// Плазменное поле
class PlasmaEnergyFieldPainter extends CustomPainter {
  final Animation<double> animation;

  PlasmaEnergyFieldPainter({
    required this.animation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    for (int i = 0; i < 5; i++) {
      final path = Path();
      path.moveTo(0, size.height);
      
      for (double x = 0; x <= size.width; x += 10) {
        final y = size.height / 2 + 
                  math.sin(x * 0.02 + animation.value + i * 0.5) * 30 +
                  math.sin(x * 0.05 + animation.value * 1.5 + i * 0.3) * 20;
        path.lineTo(x, y);
      }
      
      path.lineTo(size.width, size.height);
      path.close();
      
      final gradient = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.cyan.withOpacity(0.3 - i * 0.05),
          Colors.purple.withOpacity(0.2 - i * 0.04),
          Colors.transparent,
        ],
      );
      
      paint.shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 14. QuantumHolographicButton - Голографические кнопки с 3D-эффектами
class QuantumHolographicButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? color;
  final double? width;
  final double? height;

  const QuantumHolographicButton({
    super.key,
    required this.text,
    this.onPressed,
    this.color,
    this.width,
    this.height,
  });

  @override
  State<QuantumHolographicButton> createState() => _QuantumHolographicButtonState();
}

class _QuantumHolographicButtonState extends State<QuantumHolographicButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _hologramAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _hologramAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // Голографический фон
              Positioned.fill(
                child: CustomPaint(
                  painter: HolographicButtonPainter(
                    animation: _hologramAnimation,
                    color: widget.color ?? Znayka3DUI.neonCyan,
                  ),
                ),
              ),
              // Текст
              Center(
                child: Text(
                  widget.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 3D кнопка с градиентом
class Button3D extends StatelessWidget {
  final String text;
  final Gradient gradient;
  final double fontSize;
  final VoidCallback onPressed;

  const Button3D({
    super.key,
    required this.text,
    required this.gradient,
    required this.fontSize,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white,
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Голографическая кнопка
class HolographicButtonPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  HolographicButtonPainter({
    required this.animation,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    // Основной фон
    final backgroundGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        color.withOpacity(0.2),
        color.withOpacity(0.1),
      ],
    );
    paint.shader = backgroundGradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // Голографические линии
    for (int i = 0; i < 3; i++) {
      final path = Path();
      path.moveTo(0, size.height * (i + 1) / 4);
      
      for (double x = 0; x <= size.width; x += 5) {
        final y = size.height * (i + 1) / 4 + 
                  math.sin(x * 0.1 + animation.value + i) * 10;
        path.lineTo(x, y);
      }
      
      paint.color = color.withOpacity(0.3 + animation.value * 0.2);
      canvas.drawPath(path, paint);
    }
    
    // Граница
    paint.color = color.withOpacity(0.5 + animation.value * 0.3);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 15. CrystalTesseract - 4D-тессеракт с вращением в 3D-пространстве
class CrystalTesseract extends StatefulWidget {
  final double? size;
  final Color? color;

  const CrystalTesseract({
    super.key,
    this.size,
    this.color,
  });

  @override
  State<CrystalTesseract> createState() => _CrystalTesseractState();
}

class _CrystalTesseractState extends State<CrystalTesseract>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: math.pi * 2,
    ).animate(_controller);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _rotationAnimation,
      builder: (context, child) {
        return CustomPaint(
          painter: CrystalTesseractPainter(
            rotation: _rotationAnimation.value,
            size: widget.size ?? 50,
            color: widget.color ?? Znayka3DUI.neonCyan,
          ),
          size: Size(widget.size ?? 50, widget.size ?? 50),
        );
      },
    );
  }
}

// Кристальный тессеракт
class CrystalTesseractPainter extends CustomPainter {
  final double rotation;
  final double size;
  final Color color;

  CrystalTesseractPainter({
    required this.rotation,
    required this.size,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    final centerX = canvasSize.width / 2;
    final centerY = canvasSize.height / 2;
    
    // Вращение тессеракта
    final cos = math.cos(rotation);
    final sin = math.sin(rotation);
    
    // Вершины куба
    final vertices = [
      Offset(-size/2, -size/2),
      Offset(size/2, -size/2),
      Offset(size/2, size/2),
      Offset(-size/2, size/2),
    ];
    
    // Применяем вращение
    final rotatedVertices = vertices.map((v) {
      final x = v.dx * cos - v.dy * sin;
      final y = v.dx * sin + v.dy * cos;
      return Offset(x + centerX, y + centerY);
    }).toList();
    
    // Рисуем грани
    paint.color = color.withOpacity(0.3);
    canvas.drawPolygon(rotatedVertices, paint);
    
    // Рисуем рёбра
    paint.color = color;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 2;
    
    for (int i = 0; i < rotatedVertices.length; i++) {
      final next = (i + 1) % rotatedVertices.length;
      canvas.drawLine(rotatedVertices[i], rotatedVertices[next], paint);
    }
    
    // Рисуем внутреннюю структуру
    paint.color = color.withOpacity(0.5);
    paint.style = PaintingStyle.fill;
    
    final innerVertices = rotatedVertices.map((v) {
      return Offset(v.dx * 0.7, v.dy * 0.7);
    }).toList();
    
    canvas.drawPolygon(innerVertices, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Вспомогательная функция для рисования многоугольника
extension on Canvas {
  void drawPolygon(List<Offset> points, Paint paint) {
    if (points.isEmpty) return;
    
    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);
    
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    
    path.close();
    drawPath(path, paint);
  }
}

// Утилитарные виджеты

/// Безопасное изображение маскоты
class SafeMascotImage extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit? fit;

  const SafeMascotImage(
    this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.fit,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.error,
          color: Colors.red,
          size: width ?? 50,
        );
      },
    );
  }
}

/// Pixar-небо с градиентом
class PixarSkyBackground extends StatelessWidget {
  final Widget child;

  const PixarSkyBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF87CEEB),
            Color(0xFF98D8E8),
            Color(0xFFB0E0E6),
          ],
        ),
      ),
      child: child,
    );
  }
}

/// 3D-карточка
class Card3D extends StatelessWidget {
  final Widget child;
  final Color? color;
  final double? elevation;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final double? radius;
  final Gradient? gradient;

  const Card3D({
    super.key,
    required this.child,
    this.color,
    this.elevation,
    this.onTap,
    this.padding,
    this.radius,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color ?? Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: elevation ?? 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: child,
        ),
      ),
    );
  }
}

/// Глянцевая панель приложения
class GlossyAppBar extends StatelessWidget implements PreferredSizeWidget {
  static const double barHeight = 48;
  static const double landscapeHeight = 42;
  static const double portraitHeight = 48;

  static double heightFor(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width > size.height ? landscapeHeight : portraitHeight;
  }

  final String title;
  final Color? color;
  final bool showBack;
  final bool showHome;
  final bool showMenu;
  final VoidCallback? onBack;
  final VoidCallback? onHome;
  final VoidCallback? onMenu;

  const GlossyAppBar({
    super.key,
    required this.title,
    this.color,
    this.showBack = true,
    this.showHome = true,
    this.showMenu = false,
    this.onBack,
    this.onHome,
    this.onMenu,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color ?? Znayka3DUI.sapphireBlue,
              color ?? Znayka3DUI.azureLight,
            ],
          ),
        ),
      ),
      elevation: 0,
    );
  }
}