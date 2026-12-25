import 'package:flutter/material.dart';
import 'package:znayka/theme/app_theme.dart';

/// Единая игровая шапка для всех экранов в стиле Pixar 3D
class GameAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final bool showHome;
  final VoidCallback? onHome;
  final bool showMenu;
  final VoidCallback? onMenu;

  const GameAppBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.onBack,
    this.showHome = false,
    this.onHome,
    this.showMenu = false,
    this.onMenu,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.sapphireGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navyDeep.withValues(alpha: 0.3),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              if (showMenu)
                _GameIconButton(
                  icon: Icons.menu_rounded,
                  tooltip: 'Меню',
                  onTap: onMenu ?? () => Scaffold.maybeOf(context)?.openDrawer(),
                )
              else if (showBack)
                _GameIconButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: onBack ?? () => Navigator.pop(context),
                ),
              
              // Заголовок
              Expanded(
                child: Center(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              
              // Кнопка "Домой"
              if (showHome)
                _GameIconButton(
                  icon: Icons.home_rounded,
                  onTap: onHome ?? () => Navigator.popUntil(context, (route) => route.isFirst),
                ),
              
              // Заполнитель для симметрии
              if (!showBack && !showHome)
                const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }
}

/// Круглая 3D-кнопка для игровой шапки
class _GameIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const _GameIconButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.9),
              Colors.white.withValues(alpha: 0.7),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              offset: const Offset(0, 3),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: AppTheme.navyDeep,
          size: 20,
        ),
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}