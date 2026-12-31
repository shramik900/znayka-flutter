import 'package:flutter/material.dart';
import 'package:znayka/theme/znayka_theme.dart';

/// ZnaykaScaffold — единоверный рабочий каталог Flutter для проекта «Знайка».
///
/// Фоновый слой (Stack) рисует живой многослойный небесный градиент и мягкие
/// параллакс-облака (CustomPainter) на 100% физического экрана СНАРУЖИ SafeArea.
/// Внутри SafeArea контент адаптируется под портрет/ландшафт.
/// Если scrollable == true, оборачивает body в
/// SingleChildScrollView(physics: const BouncingScrollPhysics()),
/// чтобы исключить любые ошибки BOTTOM OVERFLOWED.
///
/// Args:
///   body: основной контент (Widget)
///   drawer: Drawer (опционально)
///   appBar: AppBar (опционально)
///   scrollable: если true, оборачивать body в SingleChildScrollView с
///               BouncingScrollPhysics
class ZnaykaScaffold extends StatefulWidget {
  final Widget body;
  final Widget? drawer;
  final PreferredSizeWidget? appBar;
  final bool scrollable;

  const ZnaykaScaffold({
    super.key,
    required this.body,
    this.drawer,
    this.appBar,
    this.scrollable = true,
  });

  @override
  State<ZnaykaScaffold> createState() => _ZnaykaScaffoldState();
}

class _ZnaykaScaffoldState extends State<ZnaykaScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clouds;
  late final AnimationController _glow;

  @override
  void initState() {
    super.initState();
    _clouds = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 45),
    )..repeat();
    _glow = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _clouds.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.scrollable
        ? SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: widget.body,
          )
        : widget.body;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: widget.appBar,
      drawer: widget.drawer,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Глубокий космос — градиент на 100% экрана СНАРУЖИ SafeArea.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  ZnaykaTheme.sapphireDeep,
                  ZnaykaTheme.sapphireBlue,
                  ZnaykaTheme.azureLight,
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
          // Мягкие параллакс-облака с неоновым оттенком.
          AnimatedBuilder(
            animation: _clouds,
            builder: (context, _) => CustomPaint(
              painter: _ParallaxCloudsPainter(_clouds.value),
              size: Size.infinite,
            ),
          ),
          // Используем мягкий световой блик снизу для глубины.
          AnimatedBuilder(
            animation: _glow,
            builder: (context, child) {
              final opacity = 0.1 + 0.05 * _glow.value;
              return Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 200,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        ZnaykaTheme.neonCyan.withOpacity(opacity.clamp(0, 0.15)),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          // Контент внутри SafeArea.
          SafeArea(child: content),
        ],
      ),
    );
  }
}

class _ParallaxCloudsPainter extends CustomPainter {
  final double t;

  _ParallaxCloudsPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // Три мягких слоя облаков, дрейфующих в разные стороны с разной скоростью.
    for (int layer = 0; layer < 3; layer++) {
      final speed = 0.025 + layer * 0.018;
      final alpha = 0.06 + layer * 0.04;
      final count = 5 + layer * 2;
      for (int i = 0; i < count; i++) {
        final w = size.width * (0.16 + layer * 0.09);
        final h = w * 0.30;
        final phase = (i / count) + t * speed + layer * 0.35;
        final x = ((phase % 1.25) - 0.12) * size.width;
        final y = size.height * (0.08 + 0.32 * ((i * 7 + layer * 11) % 10) / 10);
        canvas.drawOval(
          Rect.fromLTWH(
            x,
            y.clamp(0, size.height - h.clamp(0, size.height)),
            w,
            h,
          ),
          Paint()
            ..color = Colors.white.withOpacity(alpha.clamp(0, 0.2)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParallaxCloudsPainter old) => old.t != t;
}
