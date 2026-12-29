import 'package:flutter/material.dart';

class GameAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final bool showHome;
  final bool showMenu;
  final VoidCallback? onBack;
  final VoidCallback? onMenu;

  const GameAppBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.showHome = true,
    this.showMenu = false,
    this.onBack,
    this.onMenu,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      automaticallyImplyLeading: showBack && onBack == null,
      leading: onBack != null
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack,
            )
          : null,
      actions: [
        if (showMenu)
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: onMenu,
          ),
      ],
    );
  }
}
