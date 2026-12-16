import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/widgets/game_sx.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/graphic_assets.dart';

class MistakesScreen extends StatefulWidget {
  const MistakesScreen({super.key});
  @override
  State<MistakesScreen> createState() => _MistakesScreenState();
}

class _MistakesScreenState extends State<MistakesScreen> {
  Future<void> _markDone(String item) async {
    await SaveManager.instance.removeMistake(item);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final items = SaveManager.instance.mistakes;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        children: [
          GameHeader(
            title: 'Повтори и закрепи',
            subtitle: 'Заданий для повторения: ${items.length}',
            color: const Color(0xFF287FC4),
            asset: 'assets/pixar_fresh/subj_math.png',
            icon: Icons.refresh_rounded,
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Expanded(
              child: GameTile(
                color: const Color(0xFFE4F6EA),
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: const GraphicImage(
                              'assets/pixar_fresh/subj_math.png',
                              width: 76,
                              height: 76,
                              fit: BoxFit.cover)),
                      const SizedBox(height: 12),
                      const FitTitle(
                        'Пока нет ошибок. Так держать!',
                        fontSize: 22,
                        color: AppTheme.navy,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                          'Ошибки из упражнений появятся здесь. Их можно будет разобрать и пройти повторно.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.muted, height: 1.4)),
                    ],
                  ),
                ),
              ),
            )
          else ...[
            Expanded(child: FixedCardGrid(columns: 1, children: [
              for (final item in items)
                GameTile(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE9CF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.refresh_rounded,
                          color: Color(0xFFD77A22), size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(item,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, height: 1.3))),
                    ClayButton(
                      color: Colors.transparent,
                      foregroundColor: const Color(0xFF2EAA70),
                      borderRadius: 14,
                      padding: EdgeInsets.zero,
                      minSize: const Size(40, 40),
                      onPressed: () => _markDone(item),
                      child: const Icon(Icons.check_circle_rounded, size: 24),
                    ),
                  ]),
                ),
            ])),
            const SizedBox(height: 12),
            GameTile(
              color: const Color(0xFF20B86A),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              onTap: () async {
                for (final item in List<String>.from(items)) {
                  await SaveManager.instance.removeMistake(item);
                }
                if (mounted) setState(() {});
              },
              child: const SizedBox(
                height: 48,
                child: Center(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.check_circle_rounded, color: Colors.white),
                    SizedBox(width: 8),
                    FitTitle('Исправить ошибки', fontSize: 17, maxLines: 1),
                  ]),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
