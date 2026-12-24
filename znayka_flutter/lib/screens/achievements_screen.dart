import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:znayka/state/app_state.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/feedback_effects.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';
import 'package:znayka/widgets/progress_indicator.dart';

enum _MedalKind { gold, silver, bronze }

class _AchievementItem {
  final String title;
  final String description;
  final String ribbonText;
  final _MedalKind kind;
  final Gradient gradient;
  final bool unlocked;

  const _AchievementItem({
    required this.title,
    required this.description,
    required this.ribbonText,
    required this.kind,
    required this.gradient,
    required this.unlocked,
  });
}

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  static const List<_AchievementItem> _items = [
    _AchievementItem(
      title: 'Первые шаги',
      description: 'Пройден первый урок в школе Знайки.',
      ribbonText: '+50',
      kind: _MedalKind.gold,
      gradient: AppTheme.orangeGradient,
      unlocked: true,
    ),
    _AchievementItem(
      title: 'Знаток дробей',
      description: 'Все задания по дробям решены без ошибок.',
      ribbonText: '+100',
      kind: _MedalKind.silver,
      gradient: AppTheme.sapphireGradient,
      unlocked: true,
    ),
    _AchievementItem(
      title: 'Книголюб',
      description: 'Прочитаны все сказки из раздела литературы.',
      ribbonText: '+200',
      kind: _MedalKind.bronze,
      gradient: AppTheme.purpleGradient,
      unlocked: true,
    ),
    _AchievementItem(
      title: 'Юный эрудит',
      description: 'Отвечено верно на 25 вопросов об окружающем мире.',
      ribbonText: '+50',
      kind: _MedalKind.gold,
      gradient: AppTheme.greenGradient,
      unlocked: true,
    ),
    _AchievementItem(
      title: 'Полиглот',
      description: 'Выучены новые слова на татарском языке.',
      ribbonText: '+100',
      kind: _MedalKind.silver,
      gradient: AppTheme.redOrangeGradient,
      unlocked: true,
    ),
    _AchievementItem(
      title: 'Мастер логики',
      description: 'Победа в игре «Алгебра на весах».',
      ribbonText: '+200',
      kind: _MedalKind.bronze,
      gradient: AppTheme.greenGradient,
      unlocked: true,
    ),
    _AchievementItem(
      title: 'Исследователь',
      description: 'Проведены все опыты в лаборатории.',
      ribbonText: '+50',
      kind: _MedalKind.gold,
      gradient: AppTheme.orangeGradient,
      unlocked: false,
    ),
    _AchievementItem(
      title: 'Чемпион',
      description: 'Победа в школьной олимпиаде.',
      ribbonText: '+100',
      kind: _MedalKind.silver,
      gradient: AppTheme.purpleGradient,
      unlocked: false,
    ),
  ];

  void _showDetails(BuildContext context, _AchievementItem item) {
    if (item.unlocked) showCelebration(context, particles: 30);
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Card3D(
            padding: const EdgeInsets.all(16),
            radius: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MedalRosette(
                  kind: item.kind,
                  ribbonText: item.ribbonText,
                  size: 104,
                  locked: !item.unlocked,
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.description,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: item.unlocked
                        ? AppTheme.greenGradient
                        : AppTheme.orangeGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.unlocked ? 'Получено!' : 'Ещё не открыто',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlossyAppBar(title: 'Достижения'),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, GlossyAppBar.heightFor(context) + 8, 8, 8),
            child: LayoutBuilder(
              builder: (context, c) {
                final isLandscape = c.maxWidth > c.maxHeight;
                if (isLandscape) {
                  return Row(
                    children: [
                      Expanded(flex: 4, child: _ProgressHero(horizontal: false)),
                      const SizedBox(width: 8),
                      Expanded(flex: 6, child: _buildRewards(context, 4)),
                    ],
                  );
                }
                final heroH = (c.maxHeight * 0.24).clamp(84.0, 150.0);
                return Column(
                  children: [
                    SizedBox(height: heroH, child: _ProgressHero(horizontal: true)),
                    const SizedBox(height: 6),
                    Expanded(child: _buildRewards(context, 2)),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRewards(BuildContext context, int columns) {
    return Column(
      children: [
        const SizedBox(
          height: 22,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Награды:',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                  shadows: [
                    Shadow(color: Colors.white, blurRadius: 2, offset: Offset(0, 1)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: FittedGrid(
            itemCount: _items.length,
            crossAxisCount: columns,
            spacing: 6,
            itemBuilder: (context, i) {
              final item = _items[i];
              return Card3D(
                padding: const EdgeInsets.fromLTRB(4, 5, 4, 4),
                radius: 18,
                gradient: item.unlocked
                    ? const LinearGradient(
                        colors: [Color(0xFFFFFFFF), Color(0xFFE6F4FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFE3EEFA), Color(0xFFC4D8EE)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                onTap: () => _showDetails(context, item),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: _MedalRosette(
                            kind: item.kind,
                            ribbonText: item.ribbonText,
                            size: 105,
                            locked: !item.unlocked,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.title,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: item.unlocked
                              ? AppTheme.textDark
                              : AppTheme.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Глянцевая 3D-медаль-розетка с лентами и звездой внутри.
class _MedalRosette extends StatelessWidget {
  final _MedalKind kind;
  final String ribbonText;
  final double size;
  final bool locked;

  const _MedalRosette({
    required this.kind,
    required this.ribbonText,
    required this.size,
    this.locked = false,
  });

  @override
  Widget build(BuildContext context) {
    final height = size * 1.08;
    final bannerColor = switch (kind) {
      _MedalKind.gold => const Color(0xFFE68A00),
      _MedalKind.silver => const Color(0xFF7C93B3),
      _MedalKind.bronze => const Color(0xFF9A5627),
    };

    return SizedBox(
      width: size,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _MedalPainter(kind: kind, locked: locked),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: size * 0.11,
                vertical: size * 0.02,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(bannerColor, Colors.white, 0.35)!,
                    bannerColor,
                  ],
                ),
                borderRadius: BorderRadius.circular(size * 0.14),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.85),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: bannerColor.withValues(alpha: 0.45),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  ribbonText,
                  style: TextStyle(
                    fontSize: size * 0.16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    shadows: const [
                      Shadow(
                        color: Color(0x88000000),
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MedalPainter extends CustomPainter {
  final _MedalKind kind;
  final bool locked;

  const _MedalPainter({required this.kind, required this.locked});

  List<Color> _palette() {
    if (locked) {
      return const [Color(0xFFE2E8F0), Color(0xFFB7C5D8), Color(0xFF7B8FA8)];
    }
    return switch (kind) {
      _MedalKind.gold => const [
          Color(0xFFFFF3B0),
          Color(0xFFFFC107),
          Color(0xFFD97706),
        ],
      _MedalKind.silver => const [
          Color(0xFFF8FBFF),
          Color(0xFFBDD0E8),
          Color(0xFF748CAB),
        ],
      _MedalKind.bronze => const [
          Color(0xFFFFD8B8),
          Color(0xFFD98A4E),
          Color(0xFF9A5627),
        ],
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.41);
    final outer = w * 0.36;
    final palette = _palette();

    // Ленты-хвосты позади розетки.
    final tailPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette[1], palette[2]],
      ).createShader(Rect.fromLTWH(0, h * 0.38, w, h * 0.62));
    final leftTail = Path()
      ..moveTo(w * 0.35, h * 0.50)
      ..lineTo(w * 0.19, h * 0.96)
      ..lineTo(w * 0.31, h * 0.90)
      ..lineTo(w * 0.41, h * 0.97)
      ..lineTo(w * 0.51, h * 0.58)
      ..close();
    final rightTail = Path()
      ..moveTo(w * 0.65, h * 0.50)
      ..lineTo(w * 0.81, h * 0.96)
      ..lineTo(w * 0.69, h * 0.90)
      ..lineTo(w * 0.59, h * 0.97)
      ..lineTo(w * 0.49, h * 0.58)
      ..close();
    canvas.drawPath(leftTail, tailPaint);
    canvas.drawPath(rightTail, tailPaint);

    // Фигурная розетка.
    final rosette = Path();
    const points = 48;
    for (var i = 0; i < points; i++) {
      final angle = -math.pi / 2 + i * math.pi * 2 / points;
      final radius = i.isEven ? outer : outer * 0.86;
      final p = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        rosette.moveTo(p.dx, p.dy);
      } else {
        rosette.lineTo(p.dx, p.dy);
      }
    }
    rosette.close();

    canvas.drawShadow(rosette, palette[2].withValues(alpha: 0.65), w * 0.05, true);
    canvas.drawPath(
      rosette,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette[0], palette[1], palette[2]],
          stops: const [0.0, 0.52, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: outer)),
    );
    canvas.drawPath(
      rosette,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02
        ..color = Colors.white.withValues(alpha: 0.78),
    );

    // Внутренний диск.
    final inner = outer * 0.68;
    canvas.drawCircle(
      center,
      inner,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 0.95,
          colors: [palette[0], palette[1], palette[2]],
        ).createShader(Rect.fromCircle(center: center, radius: inner)),
    );
    canvas.drawCircle(
      center,
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.022
        ..color = Colors.white.withValues(alpha: 0.85),
    );

    // Пятиконечная звезда в центре.
    final star = Path();
    final starOuter = inner * 0.66;
    final starInner = inner * 0.30;
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final radius = i.isEven ? starOuter : starInner;
      final p = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        star.moveTo(p.dx, p.dy);
      } else {
        star.lineTo(p.dx, p.dy);
      }
    }
    star.close();
    canvas.drawPath(
      star,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(palette[0], Colors.white, 0.65)!,
            palette[0],
            palette[1],
          ],
        ).createShader(Rect.fromCircle(center: center, radius: starOuter)),
    );
    canvas.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.012
        ..color = Colors.white.withValues(alpha: 0.7),
    );

    // Глянцевый блик сверху-слева.
    final gloss = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.035
      ..color = Colors.white.withValues(alpha: 0.55);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outer * 0.82),
      math.pi * 1.05,
      math.pi * 0.42,
      false,
      gloss,
    );
  }

  @override
  bool shouldRepaint(covariant _MedalPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.locked != locked;
}

class _ProgressHero extends StatelessWidget {
  final bool horizontal;
  const _ProgressHero({required this.horizontal});

  @override
  Widget build(BuildContext context) {
    final content = horizontal
        ? Row(
            children: [
              Expanded(
                flex: 2,
                child: Image.asset('assets/images/trophy_big.png', fit: BoxFit.contain),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 5,
                child: _heroText(context),
              ),
            ],
          )
        : Column(
            children: [
              Expanded(
                child: Center(
                  child: Image.asset('assets/images/trophy_big.png', fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 4),
              _heroText(context),
            ],
          );

    return Card3D(
      padding: const EdgeInsets.all(9),
      radius: 24,
      gradient: AppTheme.goldGradient,
      child: content,
    );
  }

  Widget _heroText(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Твой прогресс',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF4A2A00),
                  shadows: [Shadow(color: Color(0x66FFFFFF), blurRadius: 2, offset: Offset(0, 1))],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${state.coins} баллов',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2C1900),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${state.achievementsCount} достижений',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF4A2A00),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircularProgress3D(
                    progress: state.progress,
                    size: 40,
                    strokeWidth: 5,
                    backgroundColor: Colors.white.withValues(alpha: 0.55),
                    progressColor: const Color(0xFF2B8CFF),
                    text: '${state.progressPercent}%',
                    textStyle: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
