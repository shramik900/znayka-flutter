import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/theme/app_theme.dart';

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
    if (items.isEmpty) {
      return ListView(padding: const EdgeInsets.all(20), children: [
        const SizedBox(height: 36),
        ClayCard(
          color: const Color(0xFFFDECEC),
          child: Column(children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset('assets/images/3d/medal_silver.png',
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                        Icons.favorite_rounded,
                        size: 54,
                        color: Color(0xFFE95B68)))),
            const SizedBox(height: 12),
            const Text('Пока пусто',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.navy)),
            const SizedBox(height: 6),
            const Text('Нажми сердечко на задании, чтобы сохранить урок сюда.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.muted)),
          ]),
        ),
      ]);
    }
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          const Text('Твоё избранное',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.navy)),
          const SizedBox(height: 12),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: ClayCard(
                  color: Colors.white,
                  padding: const EdgeInsets.all(14),
                  onTap: () => Navigator.of(context).pop(),
                  child: Row(children: [
                    const Icon(Icons.favorite_rounded,
                        color: Color(0xFFE95B68), size: 26),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(item,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800))),
                  ])),
            ),
        ]);
  }
}
