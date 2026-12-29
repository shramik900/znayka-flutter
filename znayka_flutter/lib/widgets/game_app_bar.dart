import 'package:flutter/material.dart';
import 'package:znayka/theme/app_theme.dart';

/// Синяя шапка GameAppBar с логотипом "Знайка" и кнопкой меню
/// для альбомной ориентации.
class GameAppBar extends StatelessWidget implements PreferredSizeWidget {
  static const double barHeight = 60;

  final VoidCallback? onMenu;
  final bool showMenu;

  const GameAppBar({
    super.key,
    this.onMenu,
    this.showMenu = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(barHeight);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: barHeight,
      decoration: BoxDecoration(
        gradient: AppTheme.headerGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.75),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darken(AppTheme.navyDeep, 0.3).withValues(alpha: 0.85),
            blurRadius: 0,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: AppTheme.primaryBlue.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              // Кнопка меню
              if (showMenu)
                _MenuButton(
                  onTap: onMenu ?? () => Scaffold.of(context).openDrawer(),
                ),
              const SizedBox(width: 10),
              // Логотип "Знайка"
              Row(
                children: [
                  Image.asset(
                    'assets/images/logo_book.png',
                    width: 32,
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Знайка',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Color(0xAA0A2C66),
                          offset: Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatefulWidget {
  final VoidCallback onTap;

  const _MenuButton({required this.onTap});

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        setState(() => _pressed = true);
      },
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1.0,
        duration: Duration(milliseconds: _pressed ? 80 : 320),
        curve: _pressed ? Curves.easeOut : Curves.elasticOut,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF9AD9FF), Color(0xFF2B8CFF), Color(0xFF0D5CE5)],
              stops: [0.0, 0.55, 1.0],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.85),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0B4CB8).withValues(alpha: 0.45),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            Icons.menu_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}