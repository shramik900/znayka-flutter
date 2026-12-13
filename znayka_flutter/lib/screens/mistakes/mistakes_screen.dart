import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/clay_card.dart';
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
        children: const [
          SizedBox(height: 36),
          ClayCard(
            color: Color(0xFFE4F6EA),
            child: Column(children: [
              Icon(Icons.emoji_events_rounded, size: 54, color: Color(0xFF32A56A)),
              SizedBox(height: 12),
              Text('Пока нет ошибок. Так держать!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppTheme.navy)),
              SizedBox(height: 6),
              Text('Ошибки из упражнений появятся здесь. Их можно будет разобрать и пройти повторно.',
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
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.navy)),
        const SizedBox(height: 5),
        Text('Заданий для повторения: ${items.length}',
          style: const TextStyle(color: AppTheme.muted)),
        const SizedBox(height: 12),
        for (final item in items)
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFFFE9CF),
                child: Icon(Icons.refresh_rounded, color: Color(0xFFD77A22)),
              ),
              title: Text(item, style: const TextStyle(fontWeight: FontWeight.w800)),
              trailing: IconButton(
                tooltip: 'Отметить выполненным',
                icon: const Icon(Icons.check_circle_rounded, color: Color(0xFF2EAA70)),
                onPressed: () => _markDone(item),
              ),
            ),
          ),
      ],
    );
  }
}
