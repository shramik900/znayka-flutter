import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/theme/app_theme.dart';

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
    if (items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SizedBox(height: 36),
          ClayCard(
            color: Color(0xFFE4F6EA),
            child: Column(children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset('assets/images/3d/medal_gold.png',
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                          Icons.emoji_events_rounded,
                          size: 54,
                          color: Color(0xFF32A56A)))),
              SizedBox(height: 12),
              Text('Пока нет ошибок. Так держать!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.navy)),
              SizedBox(height: 6),
              Text(
                  'Ошибки из упражнений появятся здесь. Их можно будет разобрать и пройти повторно.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.muted)),
            ]),
          ),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        const Text('Повтори и закрепи',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppTheme.navy)),
        const SizedBox(height: 5),
        Text('Заданий для повторения: ${items.length}',
            style: const TextStyle(color: AppTheme.muted)),
        const SizedBox(height: 12),
        Row(children: [
          const Icon(Icons.smart_toy_rounded,
              color: Color(0xFF1689F5), size: 22),
          const SizedBox(width: 8),
          const Expanded(
              child: Text('Повтори задания ниже и отметь выполненные галочкой.',
                  style: TextStyle(
                      color: Color(0xFF667C9C), fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 12),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: ClayCard(
              color: Colors.white,
              padding: const EdgeInsets.all(14),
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
                        style: const TextStyle(fontWeight: FontWeight.w800))),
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
          ),
        const SizedBox(height: 14),
        ClayButton(
          color: const Color(0xFF20B86A),
          foregroundColor: Colors.white,
          borderRadius: 20,
          onPressed: () async {
            for (final item in List<String>.from(items)) {
              await SaveManager.instance.removeMistake(item);
            }
            if (mounted) setState(() {});
          },
          child: const Text('Исправить ошибки',
              style: TextStyle(fontWeight: FontWeight.w900)),
        ),
      ],
    );
  }
}
