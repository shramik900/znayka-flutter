import 'package:flutter/material.dart';

/// Safe3DAsset — безопасный виджет 3D-картинки / 3D-иконки.
///
/// Если файл по пути загружается — рендерится с `BoxFit.contain` и мягким
/// радиальным свечением (`BoxShadow`). В `errorBuilder` рендерится объёмная
/// 3D-иконка с градиентной подложкой, а не крестик ошибки.
///
/// Запрещено выводить пустые синие круги!
class Safe3DAsset extends StatelessWidget {
  final String path;
  final IconData fallbackIcon;
  final double size;
  final Color glowColor;
  final bool showGlow;

  const Safe3DAsset({
    super.key,
    required this.path,
    required this.fallbackIcon,
    this.size = 80,
    this.glowColor = Colors.blueAccent,
    this.showGlow = true,
  }) : assert(size > 0);

  Widget _buildFallback3DIcon() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF2B8CFF), Color(0xFF0D5CE5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: glowColor.withOpacity(0.45),
            blurRadius: size * 0.18,
            offset: Offset(0, size * 0.06),
          ),
          BoxShadow(
            color: glowColor.withOpacity(0.25),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          fallbackIcon,
          size: size * 0.50,
          color: Colors.white,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showGlow)
            Container(
              width: size * 1.15,
              height: size * 1.15,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    glowColor.withOpacity(0.25),
                    glowColor.withOpacity(0.05),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.12),
            child: Image.asset(
              path,
              width: size,
              height: size,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  _buildFallback3DIcon(),
            ),
          ),
        ],
      ),
    );
  }
}
