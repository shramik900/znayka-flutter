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

  const Safe3DAsset({
    super.key,
    required this.path,
    required this.fallbackIcon,
    this.size = 80,
    this.glowColor = Colors.blueAccent,
  }) : assert(size > 0);

  Widget _buildFallback3DIcon() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size / 2),
        gradient: const LinearGradient(
          colors: [Color(0xFF2B8CFF), Color(0xFF0D5CE5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: glowColor.withOpacity(0.35),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Icon(
        fallbackIcon,
        size: size * 0.55,
        color: Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _buildFallback3DIcon(),
      ),
    );
  }
}
