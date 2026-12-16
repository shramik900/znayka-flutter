import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/game_sx.dart';
import '../../core/widgets/graphic_assets.dart';

/// «Избранное»: сохранённые уроки (ставится сердечком на экране викторины).
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    final items = SaveManager.instance.favorites;
    return Scaffold(
      appBar: AppBar(title: const Text('Избранное')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          children: [
            const GameHeader(
              title: 'Твоё избранное',
              subtitle: 'Уроки, сохранённые сердечком',
              color: Color(0xFFEC5FA8),
              asset: 'assets/images/3d/medal_silver.png',
              icon: Icons.favorite_rounded,
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Expanded(
                child: GameTile(
                  color: const Color(0xFFFDECEC),
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: const GraphicImage(
                                'assets/images/3d/medal_silver.png',
                                width: 76,
                                height: 76,
                                fit: BoxFit.cover)),
                        const SizedBox(height: 12),
                        const FitTitle('Пока пусто',
                            fontSize: 22, color: AppTheme.navy),
                        const SizedBox(height: 8),
                        const Text(
                            'Нажми сердечко на задании, чтобы сохранить урок сюда.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.muted, height: 1.4)),
                      ],
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: FixedCardGrid(columns: 1, children: [
                  for (final item in items)
                    GameTile(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      onTap: () => Navigator.of(context).pop(),
                      child: Row(children: [
                        const Icon(Icons.favorite_rounded,
                            color: Color(0xFFE95B68), size: 26),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text(item,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, height: 1.3))),
                      ]),
                    ),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}
