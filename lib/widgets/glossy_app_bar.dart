import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/theme/app_theme.dart';

/// Изогнутая глянцевая 3D-шапка из сапфирового градиента.
/// Компактная: 42 px в ландшафте и 48 px в портрете.
class GlossyAppBar extends StatelessWidget implements PreferredSizeWidget {
  static const double barHeight = 48;
  static const double landscapeHeight = 42;
  static const double portraitHeight = 48;

  static double heightFor(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width > size.height ? landscapeHeight : portraitHeight;
  }

  final String title;
  final bool showBack;
  final bool showHome;
  final bool showMenu;
  final VoidCallback? onBack;
  final VoidCallback? onHome;

  const GlossyAppBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.showHome = true,
    this.showMenu = true,
    this.onBack,
    this.onHome,
  });

  @override
  Size get preferredSize => const Size.fromHeight(portraitHeight);

  @override
  Widget build(BuildContext context) {
    final height = heightFor(context);
    final compact = height <= landscapeHeight;
    final buttonSize = compact ? 30.0 : 36.0;
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: AppTheme.headerGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.65),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darken(AppTheme.navyDeep, 0.35).withValues(alpha: 0.92),
            blurRadius: 0,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppTheme.primaryBlue.withValues(alpha: 0.38),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(19)),
        child: Stack(
          children: [
            // Верхний глянцевый блик шапки.
            Positioned(
              top: 0,
              left: 6,
              right: 6,
              height: compact ? 16 : 20,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.34),
                        Colors.white.withValues(alpha: 0.02),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  if (showBack)
                    _Round3DButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Назад',
                      size: buttonSize,
                      iconSize: compact ? 17 : 20,
                      onTap: onBack ??
                          () {
                            final nav = Navigator.of(context);
                            if (nav.canPop()) nav.pop();
                          },
                    ),
                  if (showBack && showMenu) const SizedBox(width: 6),
                  if (showMenu)
                    Builder(
                      builder: (ctx) => _Round3DButton(
                        icon: Icons.menu_rounded,
                        tooltip: 'Меню',
                        size: buttonSize,
                        iconSize: compact ? 17 : 20,
                        onTap: () => Scaffold.of(ctx).openDrawer(),
                      ),
                    ),
                  if (showBack || showMenu) const SizedBox(width: 6),
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          title,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: compact ? 18 : 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            shadows: const [
                              Shadow(
                                color: Color(0xAA0A2C66),
                                offset: Offset(0, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (showHome)
                    _Round3DButton(
                      icon: Icons.home_rounded,
                      tooltip: 'На главную',
                      size: buttonSize,
                      iconSize: compact ? 17 : 20,
                      onTap: onHome ??
                          () => Navigator.of(context)
                              .popUntil((route) => route.isFirst),
                    )
                  else if (showBack || showMenu)
                    SizedBox(width: buttonSize),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Round3DButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final double size;
  final double iconSize;

  const _Round3DButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.size = 36,
    this.iconSize = 20,
  });

  @override
  State<_Round3DButton> createState() => _Round3DButtonState();
}

class _Round3DButtonState extends State<_Round3DButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          HapticFeedback.lightImpact();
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
            width: widget.size,
            height: widget.size,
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
                width: 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0B4CB8).withValues(alpha: 0.45),
                  blurRadius: 7,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(widget.icon, color: Colors.white, size: widget.iconSize),
          ),
        ),
      ),
    );
  }
}
