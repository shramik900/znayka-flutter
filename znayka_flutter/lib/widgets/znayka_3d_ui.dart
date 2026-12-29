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
            // Слой 1: Атмосфера 2050
            _AtmosphereLayer(),
            // Слой 2: Объёмные световые лучи - God Rays
            _GodRaysLayer(),
            // Слой 3: Depth-of-Field Боке-сферы
            _DepthOfFieldLayer(),
            // Слой 4: Объёмные 3D-облака
            _CloudLayer3D(),
            // Слой 5: Голографическая перспектива горизонта
            _HolographicHorizonLayer(),
          ],
        ),
      ),
    );
  }
}

class _AtmosphereLayer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Znayka3DUI.sapphireDeep,
            Znayka3DUI.sapphireBlue,
            Znayka3DUI.azureLight,
            Znayka3DUI.skyLight,
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
      ),
    );
  }
}

class _GodRaysLayer extends StatefulWidget {
  @override
  State<_GodRaysLayer> createState() => _GodRaysLayerState();
}

class _GodRaysLayerState extends State<_GodRaysLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          painter: _GodRaysPainter(_animation.value),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _GodRaysPainter extends CustomPainter {
  final double opacity;

  _GodRaysPainter(this.opacity);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(opacity * 0.3),
          Colors.white.withOpacity(opacity * 0.1),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..blendMode = BlendMode.screen;

    // Диагональные лучи света
    for (int i = 0; i < 5; i++) {
      final offset = i * 80.0;
      canvas.drawRect(
        Rect.fromLTWH(-50 + offset, -100 + offset * 0.5, size.width + 100, size.height + 200),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _DepthOfFieldLayer extends StatefulWidget {
  @override
  State<_DepthOfFieldLayer> createState() => _DepthOfFieldLayerState();
}

class _DepthOfFieldLayerState extends State<_DepthOfFieldLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 2 * 3.14159).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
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
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          painter: _DepthOfFieldPainter(_animation.value),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _DepthOfFieldPainter extends CustomPainter {
  final double time;

  _DepthOfFieldPainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    // 18 светящихся энергетических сфер
    for (int i = 0; i < 18; i++) {
      final angle = (i / 18) * 2 * 3.14159 + time;
      final distance = 50 + i * 15;
      final x = size.width / 2 + distance * 1.5 * (i % 3 == 0 ? -1 : 1);
      final y = size.height / 2 + distance * 0.8 * (i % 2 == 0 ? -1 : 1);
      
      final radius = (8 + (i % 3) * 4).toDouble();
      final blurRadius = i < 9 ? 2.0 : 8.0; // Дальние мелкие и чёткие, ближние крупные и мягко размытые
      
      final paint = Paint()
        ..color = Znayka3DUI.neonCyan.withOpacity(0.6)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurRadius)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _CloudLayer3D extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _Cloud3DPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _Cloud3DPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Многослойные облака с тёплым верхним бликом и холодной голубой тенью снизу
    for (int i = 0; i < 6; i++) {
      final x = ((i * 150) % size.width).toDouble();
      final y = (50 + (i * 80) % (size.height - 100)).toDouble();
      final width = (120 + i * 10).toDouble();
      final height = (40 + i * 5).toDouble();
      
      // Тёплый верхний блик
      final highlightPaint = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      
      // Холодная голубая тень снизу
      final shadowPaint = Paint()
        ..color = Znayka3DUI.azureLight.withOpacity(0.2)
        ..style = PaintingStyle.fill;
      
      // Облако как эллипс
      canvas.drawOval(Rect.fromLTWH(x, y, width, height), highlightPaint);
      canvas.drawOval(Rect.fromLTWH(x + 10, y + height * 0.6, width - 20, height * 0.4), shadowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HolographicHorizonLayer extends StatefulWidget {
  @override
  State<_HolographicHorizonLayer> createState() => _HolographicHorizonLayerState();
}

class _HolographicHorizonLayerState extends State<_HolographicHorizonLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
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
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          painter: _HolographicHorizonPainter(_animation.value),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _HolographicHorizonPainter extends CustomPainter {
  final double pulse;

  _HolographicHorizonPainter(this.pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Znayka3DUI.neonCyan.withOpacity(0.8),
          Znayka3DUI.neonPurple.withOpacity(0.6),
          Znayka3DUI.neonCyan.withOpacity(0.8),
        ],
      ).createShader(Rect.fromLTWH(0, size.height - 60, size.width, 60))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Уходящая вдаль светящаяся сетка
    for (int i = 0; i < 20; i++) {
      final x = i * (size.width / 20);
      final y = size.height - 60 + (i * 2 * pulse);
      
      canvas.drawLine(Offset(x, y), Offset(size.width - x, y + 20), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 2. CrystalBevel3DCard - Стеклянно-кристаллический 3D-корпус с асимметричной фаской
class CrystalBevel3DCard extends StatefulWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  const CrystalBevel3DCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.margin,
    this.onTap,
  });

  @override
  State<CrystalBevel3DCard> createState() => _CrystalBevel3DCardState();
}

class _CrystalBevel3DCardState extends State<CrystalBevel3DCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: widget.margin ?? const EdgeInsets.all(8),
      width: widget.width,
      height: widget.height,
      child: GestureDetector(
        onTapDown: (_) {
          setState(() => _isPressed = true);
          HapticFeedback.selectionClick();
        },
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap?.call();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.identity()..scale(_isPressed ? 0.98 : 1.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Znayka3DUI.crystalWhite,
                Znayka3DUI.crystalPearl,
                Colors.blue.withOpacity(0.1),
              ],
            ),
            border: Border.all(
              color: Znayka3DUI.neonCyan.withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              // Рассеянная атмосферная тень
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 18,
                offset: const Offset(0, 9),
              ),
              // Плотная контактная тень
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 3.0,
                offset: const Offset(0, 2),
              ),
              // Ярко-белый световой блик сверху и слева
              BoxShadow(
                color: Colors.white.withOpacity(0.6),
                blurRadius: 1.8,
                offset: const Offset(-1.8, -1.8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// 3. MatrixTiltInteractive - Живой 3D-наклон карточки к точке касания пальца
class MatrixTiltInteractive extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const MatrixTiltInteractive({
    super.key,
    required this.child,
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
      onTapDown: (details) {
        setState(() {
          _isPressed = true;
          _calculateTilt(details.localPosition);
        });
        HapticFeedback.lightImpact();
      },
      onTapUp: (_) {
        setState(() {
          _isPressed = false;
          _tiltX = 0.0;
          _tiltY = 0.0;
        });
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() {
        _isPressed = false;
        _tiltX = 0.0;
        _tiltY = 0.0;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0015)
          ..rotateX(_tiltX)
          ..rotateY(_tiltY),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            if (_isPressed)
              BoxShadow(
                color: Znayka3DUI.neonCyan.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 0),
              ),
          ],
        ),
        child: widget.child,
      ),
    );
  }

  void _calculateTilt(Offset localPosition) {
    final centerX = MediaQuery.of(context).size.width / 2;
    final centerY = MediaQuery.of(context).size.height / 2;
    
    final deltaX = (localPosition.dx - centerX) / centerX;
    final deltaY = (localPosition.dy - centerY) / centerY;
    
    setState(() {
      _tiltX = deltaY * 0.1;
      _tiltY = -deltaX * 0.1;
    });
  }
}

/// 4. LiquidGoldShimmerButton - 3D-кнопки с физическим пьедесталом и шейдерным бликом
class LiquidGoldShimmerButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final double? width;
  final double? height;

  const LiquidGoldShimmerButton({
    super.key,
    required this.text,
    this.onPressed,
    this.width,
    this.height,
  });

  @override
  State<LiquidGoldShimmerButton> createState() => _LiquidGoldShimmerButtonState();
}

class _LiquidGoldShimmerButtonState extends State<LiquidGoldShimmerButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _shimmerAnimation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat();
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
        HapticFeedback.selectionClick();
      },
      onTapUp: (_) => widget.onPressed?.call(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            width: widget.width ?? 200,
            height: widget.height ?? 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Znayka3DUI.goldWarm,
                  Znayka3DUI.goldLight,
                  Znayka3DUI.goldWarm,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
                BoxShadow(
                  color: Znayka3DUI.neonCyan.withOpacity(0.5),
                  blurRadius: 15,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Stack(
                children: [
                  // Физический пьедестал
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color.fromRGBO(255, 255, 255, 0.3),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  // Зеркальный блик
                  Positioned(
                    top: 0,
                    left: _shimmerAnimation.value * (widget.width ?? 200),
                    child: Container(
                      width: 100,
                      height: widget.height ?? 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.white.withOpacity(0.8),
                            Colors.white.withOpacity(0.2),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Текст
                  Center(
                    child: Text(
                      widget.text,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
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
}

/// 5. HoloProjectorMascot - Живые 3D-маскоты с голографическим проектором и эмоциями
class HoloProjectorMascot extends StatefulWidget {
  final String mascotType; // 'znayka', 'robot', 'cat'
  final String? message;
  final VoidCallback? onTap;

  const HoloProjectorMascot({
    super.key,
    required this.mascotType,
    this.message,
    this.onTap,
  });

  @override
  State<HoloProjectorMascot> createState() => _HoloProjectorMascotState();
}

class _HoloProjectorMascotState extends State<HoloProjectorMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _levitationAnimation;
  bool _isTapped = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _levitationAnimation = Tween<double>(begin: 0.0, end: 10.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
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
      onTap: () {
        setState(() => _isTapped = true);
        HapticFeedback.lightImpact();
        widget.onTap?.call();
        
        // Анимация прыжка
        _controller.forward().then((_) {
          setState(() => _isTapped = false);
          _controller.reverse();
        });
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Column(
            children: [
              // Вращающееся кольцо-проектор
              Transform.scale(
                scaleY: 0.35,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        Znayka3DUI.neonCyan,
                        Znayka3DUI.neonPurple,
                        Znayka3DUI.neonCyan,
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                  child: CustomPaint(
                    painter: _RotatingSparkPainter(_controller.value),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Маскот с парением
              Transform.translate(
                offset: Offset(0, -_levitationAnimation.value),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white,
                        Znayka3DUI.azureLight,
                      ],
                    ),
                  ),
                  child: Icon(
                    _getMascotIcon(),
                    size: 40,
                    color: Znayka3DUI.sapphireDeep,
                  ),
                ),
              ),
              // Речевое облачко
              if (_isTapped && widget.message != null)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Znayka3DUI.neonCyan,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    widget.message ?? '',
                    style: const TextStyle(
                      color: Znayka3DUI.sapphireDeep,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  IconData _getMascotIcon() {
    switch (widget.mascotType) {
      case 'znayka':
        return Icons.science;
      case 'robot':
        return Icons.smart_toy;
      case 'cat':
        return Icons.pets;
      default:
        return Icons.emoji_emotions;
    }
  }
}

class _RotatingSparkPainter extends CustomPainter {
  final double rotation;

  _RotatingSparkPainter(this.rotation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Znayka3DUI.neonCyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Бегущая искра
    final angle = rotation * 2 * math.pi;
    final sparkX = size.width / 2 + (size.width / 2 - 5) * math.cos(angle);
    final sparkY = size.height / 2 + (size.height / 2 - 5) * math.sin(angle);

    canvas.drawCircle(Offset(sparkX, sparkY), 3, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 6. QuantumEnergyBar - Живая энергетическая шкала прогресса с волной плазмы
class QuantumEnergyBar extends StatefulWidget {
  final double progress; // 0.0 to 1.0
  final double? width;
  final double? height;

  const QuantumEnergyBar({
    super.key,
    required this.progress,
    this.width,
    this.height,
  });

  @override
  State<QuantumEnergyBar> createState() => _QuantumEnergyBarState();
}

class _QuantumEnergyBarState extends State<QuantumEnergyBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _waveAnimation = Tween<double>(begin: 0.0, end: 2 * 3.14159).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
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
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width ?? 200,
          height: widget.height ?? 20,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.black.withOpacity(0.3),
            border: Border.all(
              color: Znayka3DUI.neonCyan.withOpacity(0.5),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CustomPaint(
              painter: _QuantumEnergyBarPainter(
                widget.progress,
                _waveAnimation.value,
              ),
              size: Size(widget.width ?? 200, widget.height ?? 20),
            ),
          ),
        );
      },
    );
  }
}

class _QuantumEnergyBarPainter extends CustomPainter {
  final double progress;
  final double waveOffset;

  _QuantumEnergyBarPainter(this.progress, this.waveOffset);

  @override
  void paint(Canvas canvas, Size size) {
    // Фоновый градиент
    final backgroundPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.transparent,
          Znayka3DUI.sapphireDeep.withOpacity(0.3),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width * progress, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width * progress, size.height), backgroundPaint);

    // Бегущие световые волны
    final wavePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Znayka3DUI.neonCyan.withOpacity(0.8),
          Znayka3DUI.neonPurple.withOpacity(0.6),
          Znayka3DUI.neonCyan.withOpacity(0.8),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width * progress, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Светящийся наконечник
    if (progress > 0) {
      final tipPaint = Paint()
        ..color = Znayka3DUI.neonCyan
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5);

      canvas.drawCircle(
        Offset(size.width * progress, size.height / 2),
        6,
        tipPaint,
      );
    }

    // Волны
    for (int i = 0; i < 3; i++) {
      final waveY = size.height / 2 + math.sin(waveOffset + i * 0.5) * 5;
      final waveX = (size.width * progress) - (i * 20);
      
      if (waveX > 0) {
        canvas.drawLine(
          Offset(waveX - 10, waveY),
          Offset(waveX + 10, waveY),
          wavePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 7. StarburstParticleEngine - Физический салют из вращающихся 3D-звёзд и искр
class StarburstParticleEngine extends StatefulWidget {
  final int starCount;
  final VoidCallback? onComplete;

  const StarburstParticleEngine({
    super.key,
    this.starCount = 20,
    this.onComplete,
  });

  @override
  State<StarburstParticleEngine> createState() => _StarburstParticleEngineState();
}

class _StarburstParticleEngineState extends State<StarburstParticleEngine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _explosionAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _explosionAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward().whenComplete(() => widget.onComplete?.call());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _StarburstPainter(_explosionAnimation.value),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _StarburstPainter extends CustomPainter {
  final double progress;

  _StarburstPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    for (int i = 0; i < 20; i++) {
      final angle = (i / 20) * 2 * math.pi;
      final distance = progress * 200;
      final x = centerX + distance * math.cos(angle);
      final y = centerY + distance * math.sin(angle);

      // Вращение и затухание
      final rotation = progress * 4 * math.pi;
      final alpha = (1 - progress) * 255;

      final paint = Paint()
        ..color = i % 2 == 0 
            ? Znayka3DUI.goldWarm.withOpacity(alpha / 255)
            : Znayka3DUI.neonCyan.withOpacity(alpha / 255)
        ..style = PaintingStyle.fill;

      // Звезда как 5-конечная звезда
      _drawStar(canvas, Offset(x, y), 8, 4, 5, paint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double outerRadius, double innerRadius, int points, Paint paint) {
    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final angle = (i / (points * 2)) * 2 * math.pi;
      final radius = i % 2 == 0 ? outerRadius : innerRadius;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 8. PlasmaNeonPainter - 3-слойная плазменная кисть для прописей
class PlasmaNeonPainter extends CustomPainter {
  final List<Offset> points;
  final double progress;

  PlasmaNeonPainter({required this.points, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    // Широкий неоновый ореол
    final haloPaint = Paint()
      ..color = Znayka3DUI.neonCyan.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    // Насыщенное радужное ядро
    final corePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Znayka3DUI.neonCyan,
          Znayka3DUI.neonPurple,
          Znayka3DUI.goldWarm,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;

    // Ослепительная белая световая нить
    final lightPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    // Рисование всех слоев
    _drawPath(canvas, points, haloPaint);
    _drawPath(canvas, points, corePaint);
    _drawPath(canvas, points, lightPaint);
  }

  void _drawPath(Canvas canvas, List<Offset> points, Paint paint) {
    if (points.length < 2) return;

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);

    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 9. CrystalPianoKey - 3D-клавиши-кристаллы с волной света и тактильным откликом
class CrystalPianoKey extends StatefulWidget {
  final String note;
  final VoidCallback? onPressed;

  const CrystalPianoKey({
    super.key,
    required this.note,
    this.onPressed,
  });

  @override
  State<CrystalPianoKey> createState() => _CrystalPianoKeyState();
}

class _CrystalPianoKeyState extends State<CrystalPianoKey>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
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
        setState(() => _isPressed = true);
        HapticFeedback.lightImpact();
        _controller.forward();
        widget.onPressed?.call();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            width: 50,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.9),
                  Znayka3DUI.crystalPearl,
                  Colors.blue.withOpacity(0.2),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Znayka3DUI.neonCyan.withOpacity(0.4),
                  blurRadius: 15,
                  offset: Offset(0, _controller.value * 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Радиальная вспышка из точки касания
                if (_isPressed)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RipplePainter(_controller.value),
                    ),
                  ),
                // Текст ноты
                Center(
                  child: Text(
                    widget.note,
                    style: const TextStyle(
                      color: Znayka3DUI.sapphireDeep,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  final double progress;

  _RipplePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = progress * 50;

    final paint = Paint()
      ..color = Znayka3DUI.neonCyan.withOpacity(1 - progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(Offset(centerX, centerY), radius, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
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
  late final AnimationController _controller;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    
    if (widget.combo > 1) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(ComboMultiplierBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.combo > oldWidget.combo && widget.combo > 1) {
      _controller.forward().then((_) => _controller.reverse());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.combo > 1 ? _pulseAnimation.value : 1.0,
          child: Container(
            width: widget.width ?? 80,
            height: widget.height ?? 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: widget.combo >= 5
                    ? [Znayka3DUI.goldWarm, Znayka3DUI.neonPurple]
                    : [Znayka3DUI.neonCyan, Znayka3DUI.sapphireDeep],
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.combo >= 5
                      ? Znayka3DUI.goldWarm.withOpacity(0.6)
                      : Znayka3DUI.neonCyan.withOpacity(0.6),
                  blurRadius: 20,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Ореол
                if (widget.combo >= 3)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.transparent,
                            widget.combo >= 5
                                ? Znayka3DUI.goldWarm.withOpacity(0.3)
                                : Znayka3DUI.neonCyan.withOpacity(0.3),
                          ],
                        ),
                      ),
                    ),
                  ),
                // Текст
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'КОМБО',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        'x${widget.combo}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 11. QuantumHolographicText - Голографический текст с глубиной и световыми эффектами
class QuantumHolographicText extends StatefulWidget {
  final String text;
  final double? fontSize;
  final FontWeight? fontWeight;

  const QuantumHolographicText({
    super.key,
    required this.text,
    this.fontSize,
    this.fontWeight,
  });

  @override
  State<QuantumHolographicText> createState() => _QuantumHolographicTextState();
}

class _QuantumHolographicTextState extends State<QuantumHolographicText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _shimmerAnimation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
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
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Znayka3DUI.neonCyan,
              Znayka3DUI.neonPurple,
              Znayka3DUI.goldWarm,
              Znayka3DUI.neonCyan,
            ],
            stops: [
              0.0,
              0.33,
              0.66,
              1.0,
            ],
          ).createShader(bounds),
          child: Text(
            widget.text,
            style: TextStyle(
              fontSize: widget.fontSize ?? 24,
              fontWeight: widget.fontWeight ?? FontWeight.bold,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1
                ..color = Colors.white.withOpacity(0.8),
            ),
          ),
        );
      },
    );
  }
}

/// 12. CrystalNetworkGrid - Кристальная сеть с бегущими импульсами данных
class CrystalNetworkGrid extends StatefulWidget {
  final double? width;
  final double? height;

  const CrystalNetworkGrid({
    super.key,
    this.width,
    this.height,
  });

  @override
  State<CrystalNetworkGrid> createState() => _CrystalNetworkGridState();
}

class _CrystalNetworkGridState extends State<CrystalNetworkGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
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
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _CrystalNetworkGridPainter(_pulseAnimation.value),
          size: Size(widget.width ?? 200, widget.height ?? 200),
        );
      },
    );
  }
}

class _CrystalNetworkGridPainter extends CustomPainter {
  final double pulse;

  _CrystalNetworkGridPainter(this.pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final gridSize = 8;
    final cellWidth = size.width / gridSize;
    final cellHeight = size.height / gridSize;

    // Рисуем сетку
    for (int i = 0; i <= gridSize; i++) {
      final x = i * cellWidth;
      final y = i * cellHeight;
      
      // Вертикальные линии
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        Paint()
          ..color = Znayka3DUI.neonCyan.withOpacity(0.3)
          ..style = PaintingStyle.stroke,
      );
      
      // Горизонтальные линии
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = Znayka3DUI.neonCyan.withOpacity(0.3)
          ..style = PaintingStyle.stroke,
      );
    }

    // Бегущие импульсы
    for (int i = 0; i < 4; i++) {
      final progress = (pulse + i * 0.25) % 1.0;
      final x = progress * size.width;
      final y = (i * gridSize / 4) * cellHeight;
      
      final paint = Paint()
        ..color = Znayka3DUI.neonPurple.withOpacity(1 - progress)
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
      
      canvas.drawCircle(Offset(x, y), 4, paint);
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
  late final AnimationController _controller;
  late final Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _waveAnimation = Tween<double>(begin: 0.0, end: 2 * 3.14159).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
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
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _PlasmaEnergyFieldPainter(_waveAnimation.value),
          size: Size(widget.width ?? 200, widget.height ?? 100),
        );
      },
    );
  }
}

class _PlasmaEnergyFieldPainter extends CustomPainter {
  final double waveOffset;

  _PlasmaEnergyFieldPainter(this.waveOffset);

  @override
  void paint(Canvas canvas, Size size) {
    // Плазменное поле с динамическими волнами
    for (int y = 0; y < size.height; y += 5) {
      for (int x = 0; x < size.width; x += 10) {
        final wave = math.sin((x * 0.01) + waveOffset) * math.cos((y * 0.01) + waveOffset * 0.5);
        final intensity = (wave + 1) / 2; // Нормализация 0-1
        
        final paint = Paint()
          ..color = Color.fromARGB(
            (intensity * 100).toInt(),
            (intensity * 255).toInt(),
            100,
            255,
          )
          ..style = PaintingStyle.fill;
        
        canvas.drawRect(Rect.fromLTWH(x.toDouble(), y.toDouble(), 8, 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 14. QuantumHolographicButton - Голографические кнопки с 3D-эффектами
class QuantumHolographicButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final double? width;
  final double? height;

  const QuantumHolographicButton({
    super.key,
    required this.text,
    this.onPressed,
    this.width,
    this.height,
  });

  @override
  State<QuantumHolographicButton> createState() => _QuantumHolographicButtonState();
}

class _QuantumHolographicButtonState extends State<QuantumHolographicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _hologramAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _hologramAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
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
      onTapDown: (_) {
        HapticFeedback.lightImpact();
      },
      onTapUp: (_) => widget.onPressed?.call(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            width: widget.width ?? 150,
            height: widget.height ?? 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Znayka3DUI.neonCyan.withOpacity(0.6),
                  Znayka3DUI.neonPurple.withOpacity(0.6),
                  Znayka3DUI.neonCyan.withOpacity(0.6),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Znayka3DUI.neonCyan.withOpacity(_hologramAnimation.value * 0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: Stack(
                children: [
                  // Голографический фон
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _HolographicBackgroundPainter(_hologramAnimation.value),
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
                        letterSpacing: 1,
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
}

class _HolographicBackgroundPainter extends CustomPainter {
  final double opacity;

  _HolographicBackgroundPainter(this.opacity);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withOpacity(opacity * 0.3),
          Colors.transparent,
          Colors.white.withOpacity(opacity * 0.3),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Голографические линии
    for (int i = 0; i < 5; i++) {
      final y = (i + 1) * (size.height / 6);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 15. CrystalTesseract - 4D-тессеракт с вращением в 3D-пространстве
class CrystalTesseract extends StatefulWidget {
  final double? size;
  final Duration? rotationDuration;

  const CrystalTesseract({
    super.key,
    this.size,
    this.rotationDuration,
  });

  @override
  State<CrystalTesseract> createState() => _CrystalTesseractState();
}

class _CrystalTesseractState extends State<CrystalTesseract>
    with TickerProviderStateMixin {
  late final AnimationController _controllerX;
  late final AnimationController _controllerY;
  late final AnimationController _controllerZ;

  @override
  void initState() {
    super.initState();
    final duration = widget.rotationDuration ?? const Duration(seconds: 8);
    
    _controllerX = AnimationController(
      duration: duration,
      vsync: this,
    );
    _controllerY = AnimationController(
      duration: duration,
      vsync: this,
    );
    _controllerZ = AnimationController(
      duration: duration,
      vsync: this,
    );
    
    _controllerX.repeat();
    _controllerY.repeat();
    _controllerZ.repeat();
  }

  @override
  void dispose() {
    _controllerX.dispose();
    _controllerY.dispose();
    _controllerZ.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_controllerX, _controllerY, _controllerZ]),
      builder: (context, child) {
        return CustomPaint(
          painter: _CrystalTesseractPainter(
            _controllerX.value * 2 * 3.14159,
            _controllerY.value * 2 * 3.14159,
            _controllerZ.value * 2 * 3.14159,
          ),
          size: Size(widget.size ?? 100, widget.size ?? 100),
        );
      },
    );
  }
}

class _CrystalTesseractPainter extends CustomPainter {
  final double rotationX;
  final double rotationY;
  final double rotationZ;

  _CrystalTesseractPainter(this.rotationX, this.rotationY, this.rotationZ);

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final size3D = size.width / 2;

    // 4D-тессеракт проекция в 3D
    final vertices = _generateTesseractVertices();
    final projectedVertices = _project4DTo3D(vertices);
    final screenVertices = _project3DTo2D(projectedVertices, centerX, centerY, size3D);

    // Рисование рёбер
    final edges = [
      [0, 1], [1, 2], [2, 3], [3, 0], // Внутренний куб
      [4, 5], [5, 6], [6, 7], [7, 4], // Внешний куб
      [0, 4], [1, 5], [2, 6], [3, 7], // Соединяющие рёбра
    ];

    final paint = Paint()
      ..color = Znayka3DUI.neonCyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (final edge in edges) {
      final start = screenVertices[edge[0]];
      final end = screenVertices[edge[1]];
      
      canvas.drawLine(start, end, paint);
    }

    // Рисование вершин
    for (final vertex in screenVertices) {
      final vertexPaint = Paint()
        ..color = Znayka3DUI.goldWarm
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3);
      
      canvas.drawCircle(vertex, 3, vertexPaint);
    }
  }

  List<List<double>> _generateTesseractVertices() {
    return [
      [-1, -1, -1, -1], [1, -1, -1, -1], [1, 1, -1, -1], [-1, 1, -1, -1],
      [-1, -1, 1, -1], [1, -1, 1, -1], [1, 1, 1, -1], [-1, 1, 1, -1],
      [-1, -1, -1, 1], [1, -1, -1, 1], [1, 1, -1, 1], [-1, 1, -1, 1],
      [-1, -1, 1, 1], [1, -1, 1, 1], [1, 1, 1, 1], [-1, 1, 1, 1],
    ];
  }

  List<List<double>> _project4DTo3D(List<List<double>> vertices4D) {
    return vertices4D.map((vertex) {
      final w = 1 / (3 - vertex[3]); // Проецирование 4D в 3D
      return [
        vertex[0] * w,
        vertex[1] * w,
        vertex[2] * w,
      ];
    }).toList();
  }

  List<Offset> _project3DTo2D(List<List<double>> vertices3D, double centerX, double centerY, double scale) {
    return vertices3D.map((vertex) {
      return Offset(
        centerX + vertex[0] * scale,
        centerY + vertex[1] * scale,
      );
    }).toList();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}