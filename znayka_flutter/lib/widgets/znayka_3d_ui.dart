import 'package:flutter/material.dart';

/// ============================================================
/// ГЛЯНЦЕВАЯ 3D ДИЗАЙН-СИСТЕМА ПРИЛОЖЕНИЯ «ЗНАЙКА»
/// ============================================================

// Экспортируем старые компоненты для обратной совместимости
export '3d_card.dart' show Card3D;
export 'glossy_app_bar.dart' show GlossyAppBar;
export 'pixar_sky_background.dart' show PixarSkyBackground;

/// Небесный градиентный фон с полупрозрачными декоративными облаками
class ZnaykaSkyBackground extends StatelessWidget {
  final Widget child;

  const ZnaykaSkyBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF29B6F6), // Светло-голубой
            Color(0xFF81D4FA), // Средне-голубой
            Color(0xFFE1F5FE), // Очень светло-голубой
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Декоративные полупрозрачные облака
          Positioned(
            top: 50,
            left: -30,
            child: _CloudWidget(
              size: 120,
              opacity: 0.3,
            ),
          ),
          Positioned(
            top: 120,
            right: -20,
            child: _CloudWidget(
              size: 80,
              opacity: 0.25,
            ),
          ),
          Positioned(
            bottom: 80,
            left: 40,
            child: _CloudWidget(
              size: 100,
              opacity: 0.2,
            ),
          ),
          Positioned(
            bottom: 150,
            right: 60,
            child: _CloudWidget(
              size: 90,
              opacity: 0.28,
            ),
          ),
          // Основной контент
          child,
        ],
      ),
    );
  }
}

/// Декоративное облако
class _CloudWidget extends StatelessWidget {
  final double size;
  final double opacity;

  const _CloudWidget({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: size,
        height: size * 0.6,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.5),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.white.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
      ),
    );
  }
}

/// Глянцевая 3D карточка с белой полупрозрачностью и объёмной тенью
class Glossy3DCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final bool clickable;

  const Glossy3DCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.borderRadius = 20.0,
    this.onTap,
    this.clickable = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      width: width,
      height: height,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xF7FFFFFF), // Полупрозрачный белый
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: Colors.white,
          width: 1.5,
        ),
        boxShadow: [
          // Объёмная тень для 3D-эффекта
          BoxShadow(
            color: const Color(0x2E0D47A1), // Синяя тень с прозрачностью
            offset: const Offset(0, 5),
            blurRadius: 10,
          ),
          // Дополнительная мягкая тень для глубины
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            offset: const Offset(0, 3),
            blurRadius: 15,
          ),
        ],
      ),
      child: child,
    );

    if (clickable && onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: card,
        ),
      );
    }

    return card;
  }
}

/// 3D-кнопка с градиентом, нижним твёрдым бортиком и тактильным откликом
class Glossy3DButton extends StatefulWidget {
  final String text;
  final VoidCallback? onTap;
  final Color? startColor;
  final Color? endColor;
  final double? width;
  final double? height;
  final IconData? icon;
  final double borderRadius;

  const Glossy3DButton({
    super.key,
    required this.text,
    this.onTap,
    this.startColor,
    this.endColor,
    this.width,
    this.height,
    this.icon,
    this.borderRadius = 12.0,
  });

  @override
  State<Glossy3DButton> createState() => _Glossy3DButtonState();
}

class _Glossy3DButtonState extends State<Glossy3DButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        widget.startColor ?? const Color(0xFF1565C0), // Тёмно-синий
        widget.endColor ?? const Color(0xFF42A5F5), // Светло-синий
      ],
    );

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: widget.width,
        height: widget.height ?? 48,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          // Нижний твёрдый 3D-бортик (25% темнее основного цвета)
          boxShadow: [
            BoxShadow(
              color: widget.startColor ?? const Color(0xFF1565C0)
                  .withOpacity(0.25), // 25% темнее
              offset: const Offset(0, 4),
              blurRadius: 0, // Жёсткая тень для 3D-эффекта
            ),
            // Мягкая тень для глубины
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              offset: const Offset(0, 2),
              blurRadius: 4,
            ),
          ],
        ),
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(
                      widget.icon,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    widget.text,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Color(0x66000000),
                          offset: Offset(0, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Безопасная обёртка над Image.asset с обработкой ошибок декодирования
class SafeMascotImage extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? errorWidget;

  const SafeMascotImage(
    this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        // Возвращаем безопасный виджет вместо красного экрана ошибки
        return errorWidget ?? _DefaultErrorWidget(width: width, height: height);
      },
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        return child;
      },
    );
  }
}

/// Виджет по умолчанию для отображения при ошибке загрузки изображения
class _DefaultErrorWidget extends StatelessWidget {
  final double? width;
  final double? height;

  const _DefaultErrorWidget({this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.broken_image,
        color: Colors.grey[400],
        size: (width ?? height ?? 48) * 0.6,
      ),
    );
  }
}