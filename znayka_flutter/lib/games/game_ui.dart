import 'package:flutter/material.dart';
import 'package:znayka/state/app_state.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';
import 'package:znayka/widgets/progress_indicator.dart';

/// Простая шапка для игр с названием и счётом
class GameAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final int score;

  const GameAppBar({
    super.key,
    required this.title,
    required this.score,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      backgroundColor: AppTheme.primaryBlue,
      foregroundColor: Colors.white,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Text(
            'Счёт: $score',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

/// Оболочка экрана мини-игры: фирменная шапка, небо и отсутствие прокрутки.
class GameShell extends StatelessWidget {
  final String title;
  final Widget child;

  const GameShell({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlossyAppBar(title: title),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              8,
              GlossyAppBar.heightFor(context) + 6,
              8,
              8,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GameHud extends StatelessWidget {
  final String label;
  final int score;
  final String? rightText;
  final IconData rightIcon;
  final Widget? trailing;

  const GameHud({
    super.key,
    required this.label,
    required this.score,
    this.rightText,
    this.rightIcon = Icons.star_rounded,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: Card3D(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        radius: 16,
        child: Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
            ),
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: 5),
            ],
            Icon(rightIcon, size: 17, color: const Color(0xFFFFB300)),
            const SizedBox(width: 3),
            Text(
              rightText ?? 'Очки: $score',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HudIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const HudIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF6FF),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFBFE3FF), width: 1.2),
          ),
          child: Icon(icon, size: 15, color: AppTheme.primaryBlue),
        ),
      ),
    );
  }
}

/// Иллюстрация игры в скруглённой рамке (радиус 14) с лёгкой внутренней тенью.
class GameImage extends StatelessWidget {
  final String asset;
  final double radius;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Color? tint;

  const GameImage({
    super.key,
    required this.asset,
    this.radius = 14,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: LinearGradient(
            colors: tint == null
                ? const [Color(0xFFEFF9FF), Color(0xFFC8E5FF)]
                : [AppTheme.lighten(tint!, 0.55), AppTheme.lighten(tint!, 0.2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(asset, fit: fit, filterQuality: FilterQuality.medium),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  gradient: const RadialGradient(
                    radius: 0.95,
                    colors: [Colors.transparent, Color(0x2E0D2B50)],
                    stops: [0.62, 1.0],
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

/// Итоговая карточка игры с результатом и кнопками перезапуска/выхода.
/// При первом показе начисляет награду в [AppState].
class GameResultView extends StatefulWidget {
  final String title;
  final String? subtitle;
  final int score;
  final String? progressText;
  final double? progress;
  final Color? progressColor;
  final String asset;
  final VoidCallback onRestart;

  const GameResultView({
    super.key,
    required this.title,
    this.subtitle,
    required this.score,
    this.progressText,
    this.progress,
    this.progressColor,
    required this.asset,
    required this.onRestart,
  });

  @override
  State<GameResultView> createState() => _GameResultViewState();
}

class _GameResultViewState extends State<GameResultView> {
  bool _rewarded = false;

  @override
  void initState() {
    super.initState();
    _award();
  }

  void _award() {
    if (_rewarded) return;
    _rewarded = true;
    AppState.instance.recordGameCompletion(
      score: widget.score,
      gameId: widget.title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final subtitle = widget.subtitle;
    final score = widget.score;
    final progress = widget.progress;
    final progressText = widget.progressText;
    final progressColor = widget.progressColor;
    final asset = widget.asset;
    final onRestart = widget.onRestart;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 440,
          child: Card3D(
            padding: const EdgeInsets.all(14),
            radius: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 104,
                  height: 68,
                  child: GameImage(asset: asset, radius: 14),
                ),
                const SizedBox(height: 7),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                      height: 1.2,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                if (progress != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgress3D(
                        progress: progress,
                        size: 72,
                        strokeWidth: 8,
                        progressColor: progressColor ?? AppTheme.primaryBlue,
                        text: progressText,
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Очки: $score',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFE6A100),
                            ),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ],
                  )
                else
                  Text(
                    'Очки: $score',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFE6A100),
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: Button3D(
                          text: 'Играть снова',
                          gradient: AppTheme.orangeGradient,
                          fontSize: 13,
                          onPressed: onRestart,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: Button3D(
                          text: 'В меню',
                          gradient: AppTheme.sapphireGradient,
                          fontSize: 13,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
