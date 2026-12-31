import 'package:flutter/material.dart';

/// ZnaykaScaffold — единоверный рабочий каталог Flutter для проекта «Знайка».
///
/// Фоновый слой (Stack) рисует живой многослойный небесный градиент и мягкие
/// параллакс-облака (CustomPainter) на 100% физического экрана СНАРУЖИ SafeArea.
/// Внутри SafeArea контент адаптируется под портрет/ландшафт (LayoutBuilder).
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

  @override
  void initState() {
    super.initState();
    _clouds = AnimationController(vsync: this, duration: const Duration(seconds: 45))
      ..repeat();
  }

  @override
  void dispose() {
    _clouds.dispose();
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
          // Небесный градиент на 100% экрана СНАРУЖИ SafeArea:
          // #0A2463 (глубокий космос) → #1E88E5 → #81D4FA.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0A2463), Color(0xFF1E88E5), Color(0xFF81D4FA)],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
          ),
          // Мягкие параллакс-облака (CustomPainter).
          AnimatedBuilder(
            animation: _clouds,
            builder: (context, _) => CustomPaint(
              painter: _ParallaxCloudsPainter(_clouds.value),
              size: Size.infinite,
            ),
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
      final alpha = 0.07 + layer * 0.045;
      final count = 5 + layer * 2;
      for (int i = 0; i < count; i++) {
        final w = size.width * (0.17 + layer * 0.10);
        final h = w * 0.33;
        final phase = (i / count) + t * speed + layer * 0.4;
        final x = ((phase % 1.25) - 0.12) * size.width;
        final y = size.height * (0.10 + 0.30 * ((i * 7 + layer * 11) % 10) / 10);
        canvas.drawOval(
          Rect.fromLTWH(x, y.clamp(0, size.height - h.clamp(0, size.height)), w, h),
          Paint()..color = Colors.white.withOpacity(alpha.clamp(0, 0.2)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParallaxCloudsPainter old) => old.t != t;
}
