import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'wow_motion.dart';

/// Базовый движок анимации нажатия для ВСЕХ кликабельных элементов в 3D-стиле Pixar.
///
/// Физика нажатия:
/// - При касании: визуальное вдавливание (scale 0.95), сжатие нижней ступеньки тени (5dp→1dp),
///   HapticFeedback.lightImpact().
/// - При отпускании: пружинное возвращение (Curves.easeOutBack, 220мс), пробегающий глянцевый блик.
/// Каждый элемент должен иметь реальный рабочий обработчик нажатия — никаких мёртвых заглушек.
class Pressable3DWrapper extends StatefulWidget {
  const Pressable3DWrapper({
    super.key,
    required this.child,
    this.onTap,
    this.inset = 4.0,
    this.scale = 0.95,
    this.pressDuration = const Duration(milliseconds: 110),
    this.returnDuration = const Duration(milliseconds: 220),
    this.shadowElevation = 5.0,
    this.shadowPressedElevation = 1.0,
    this.borderRadius = 24.0,
    this.haptic = true,
    this.highlightColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double inset;
  final double scale;
  final Duration pressDuration;
  final Duration returnDuration;
  final double shadowElevation;
  final double shadowPressedElevation;
  final double borderRadius;
  final bool haptic;
  final Color? highlightColor;

  @override
  State<Pressable3DWrapper> createState() => _Pressable3DWrapperState();
}

class _Pressable3DWrapperState extends State<Pressable3DWrapper> {
  bool _pressed = false;

  void _onHighlight(bool v) {
    if (!mounted || _pressed == v || !widget.haptic) return;
    setState(() => _pressed = v);
    if (v && widget.onTap != null) HapticFeedback.lightImpact().ignore();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? widget.scale : 1.0,
      duration: widget.pressDuration,
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: widget.returnDuration,
        curve: Curves.easeOutBack,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity((_pressed
                      ? widget.shadowPressedElevation
                      : widget.shadowElevation) /
                  30.0),
              blurRadius: _pressed ? 4 : 18,
              offset: Offset(
                  0,
                  _pressed
                      ? widget.shadowPressedElevation
                      : widget.shadowElevation),
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.92),
              blurRadius: 6,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: _onHighlight,
              highlightColor:
                  widget.highlightColor ?? Colors.white.withOpacity(0.20),
              splashColor:
                  widget.highlightColor ?? Colors.white.withOpacity(0.30),
              borderRadius: BorderRadius.circular(widget.borderRadius),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Единый каркас для ВСЕХ экранов приложения в едином 3D-стиле Pixar.
/// Фоновый слой: bg_sky_castle.png (BoxFit.cover) + мягкий воздушный градиент.
/// Верхняя шапка: левая круглая выпуклая синяя 3D-кнопка «Назад» или «Меню» (≡),
/// центр — синяя глянцевая капсула-заголовок, справа — интерактивная пилюля звёзд.
class ZnaykaSkyScaffold extends StatelessWidget {
  const ZnaykaSkyScaffold({
    super.key,
    this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.bottomNavigationBar,
    this.drawer,
    required this.body,
    this.backgroundOpacity = 1.0,
    this.floatingActionButton,
    this.showBack = false,
  });

  final String? title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final double backgroundOpacity;
  final Widget? floatingActionButton;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: title == null
            ? null
            : Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B9EFF), Color(0xFF1A6DFF)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.6), width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 8,
                        offset: Offset(0, 3)),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.school_rounded,
                        color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      title!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Fredoka',
                        fontFamilyFallback: [
                          'Fredoka',
                          'Nunito',
                          'Roboto',
                          'sans-serif'
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        centerTitle: true,
        leading: leading ??
            (showBack
                ? Pressable3DWrapper(
                    onTap: () => Navigator.maybePop(context),
                    borderRadius: 22,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Color(0xFF3B9EFF), Color(0xFF1A6DFF)]),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.6), width: 1.5),
                        boxShadow: const [
                          BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 6,
                              offset: Offset(0, 2)),
                        ],
                      ),
                      child: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white, size: 22),
                    ),
                  )
                : null),
        actions: actions,
      ),
      body: SkyBackground(
        opacity: backgroundOpacity,
        child: SafeArea(child: body),
      ),
      bottomNavigationBar: bottomNavigationBar,
      drawer: drawer,
      floatingActionButton: floatingActionButton,
    );
  }
}

/// Объёмная глянцевая 3D-плитка для предметов, уроков и игр.
/// Закругление BorderRadius.circular(24), толстая светлая глянцевая рамка 2.5dp,
/// верхний полупрозрачный блик-дуга, нижняя объёмная цветная тень-ступенька 5dp.
class GlossySubjectTile extends StatelessWidget {
  const GlossySubjectTile({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    this.subtitle,
    this.assetPath,
    this.onTap,
    this.borderRadius = 24.0,
    this.height,
    this.width,
  });

  final String title;
  final IconData icon;
  final Color color;
  final String? subtitle;
  final String? assetPath;
  final VoidCallback? onTap;
  final double borderRadius;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final hi = Color.lerp(color, Colors.white, 0.34)!;
    final ledge = Color.lerp(color, Colors.black, 0.20)!;

    return Pressable3DWrapper(
      onTap: onTap,
      borderRadius: borderRadius,
      shadowElevation: 5,
      shadowPressedElevation: 1,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: ledge.withOpacity(0.28),
              blurRadius: 18,
              offset: const Offset(0, 9),
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.92),
              blurRadius: 5,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        hi,
                        color,
                        Color.lerp(color, Colors.black, 0.04)!,
                        ledge
                      ],
                      stops: const [0, 0.34, 0.82, 1],
                    ),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.92), width: 2.5),
                    borderRadius: BorderRadius.circular(borderRadius),
                  ),
                ),
              ),
              // Верхний блик-дуга
              Positioned(
                left: 12,
                right: 12,
                top: 0,
                height: 14,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.48),
                        Colors.white.withOpacity(0)
                      ],
                    ),
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(20)),
                  ),
                ),
              ),
              // Иконка предмета или картинка
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: assetPath != null
                      ? Image.asset(
                          assetPath!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              Icon(icon, color: Colors.white, size: 42),
                        )
                      : Icon(icon, color: Colors.white, size: 42),
                ),
              ),
              // Плашка названия снизу
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 40,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, ledge.withOpacity(0.70)],
                    ),
                    borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(borderRadius)),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Fredoka',
                          fontFamilyFallback: [
                            'Fredoka',
                            'Nunito',
                            'Roboto',
                            'sans-serif'
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (subtitle != null)
                Positioned(
                  left: 8,
                  right: 8,
                  top: 70,
                  child: Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.94),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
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

/// Большая выпуклая 3D-кнопка действия внутри Pressable3DWrapper.
/// Градиентные цвета с нижней 3D-ступенькой, верхним глянцевым бликом,
/// белой обводкой 1.5dp и округлым шрифтом Fredoka.
class VolumeActionButton extends StatelessWidget {
  const VolumeActionButton({
    super.key,
    required this.text,
    this.onPressed,
    this.color = const Color(0xFFFF9F1C),
    this.secondColor = const Color(0xFFF97316),
    this.stepColor = const Color(0xFFC2410C),
    this.textColor = Colors.white,
    this.borderRadius = 28.0,
    this.height = 56.0,
    this.fontSize = 18,
    this.icon,
    this.showStep = true,
  });

  final String text;
  final VoidCallback? onPressed;
  final Color color;
  final Color secondColor;
  final Color stepColor;
  final Color textColor;
  final double borderRadius;
  final double height;
  final double fontSize;
  final IconData? icon;
  final bool showStep;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Pressable3DWrapper(
      onTap: onPressed,
      borderRadius: borderRadius,
      shadowElevation: 6,
      shadowPressedElevation: 2,
      child: Container(
        height: height,
        width: double.infinity,
        foregroundDecoration: enabled
            ? null
            : BoxDecoration(
                color: const Color(0x66000000),
                borderRadius: BorderRadius.circular(borderRadius)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: stepColor.withOpacity(0.40),
              blurRadius: 18,
              offset: const Offset(0, 9),
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.92),
              blurRadius: 6,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: ShimmerSweep(
            borderRadius: borderRadius,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.lerp(color, Colors.white, 0.30)!,
                          color,
                          secondColor,
                          stepColor
                        ],
                        stops: const [0, 0.30, 0.82, 1],
                      ),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.92), width: 1.5),
                      borderRadius: BorderRadius.circular(borderRadius),
                    ),
                  ),
                ),
                // Верхний блик
                Positioned(
                  left: 14,
                  right: 14,
                  top: 0,
                  height: 16,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.45),
                          Colors.white.withOpacity(0)
                        ],
                      ),
                      borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(24)),
                    ),
                  ),
                ),
                // Нижняя ступенька тени
                if (showStep)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [stepColor.withOpacity(0.65), stepColor],
                        ),
                        borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(borderRadius)),
                      ),
                    ),
                  ),
                // Контент
                Positioned.fill(
                  child: Center(
                    child: DefaultTextStyle(
                      style: TextStyle(
                        color: textColor,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Fredoka',
                        fontFamilyFallback: const [
                          'Fredoka',
                          'Nunito',
                          'Roboto',
                          'sans-serif'
                        ],
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (icon != null) ...[
                              Icon(icon, color: textColor, size: fontSize - 2),
                              const SizedBox(width: 8),
                            ],
                            Text(text, maxLines: 1),
                          ],
                        ),
                      ),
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
}

/// Стеклянная панель (GlassPanel) для карточек, экранов и шторки Drawer.
/// Полупрозрачный ледяной фон (Colors.white.withOpacity(0.80)),
/// скругление 24dp, белая рамка 1.5dp, мягкая тень.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 24.0,
    this.opacity = 0.80,
    this.borderWidth = 1.5,
    this.shadowBlur = 20,
  });

  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final double opacity;
  final double borderWidth;
  final double shadowBlur;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(opacity),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
            color: Colors.white.withOpacity(0.6), width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: shadowBlur,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Звёздная пилюля (AppBar правый угол): интерактивная кнопка «Бонусы и награды».
class StarBadge extends StatelessWidget {
  const StarBadge({super.key, required this.stars, required this.onTap});

  final int stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable3DWrapper(
      onTap: onTap,
      borderRadius: 24,
      shadowElevation: 4,
      shadowPressedElevation: 1,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4A8FFF), Color(0xFF7654E8)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white, width: 1.2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x443C70D2), blurRadius: 12, offset: Offset(0, 5)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.card_giftcard_rounded,
                color: Color(0xFFFFE18A), size: 20),
            const SizedBox(width: 6),
            Text(
              '⭐ $stars',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 14,
                fontFamily: 'Fredoka',
                fontFamilyFallback: [
                  'Fredoka',
                  'Nunito',
                  'Roboto',
                  'sans-serif'
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
