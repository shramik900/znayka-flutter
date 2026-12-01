import 'package:flutter/material.dart';
import '../../core/widgets/clay_card.dart';
import 'everest_environment_screen.dart';

class OlympiadsScreen extends StatelessWidget {
  const OlympiadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const names = [
      'Эверест',
      'Мудрая Сова',
      'Юный Эрудит',
      'Формула Успеха',
      'Кубок Ломоносова',
      'Умники Татарстана',
      'Кенгуру',
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClayCard(
          color: const Color(0xFF6554C0),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.emoji_events, size: 48, color: Colors.amber),
              Text(
                'Олимпиада «Эверест»',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text('Окружающий мир и логика · вопросы перемешиваются',
                  style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final name in names)
          Card(
            child: ListTile(
              leading: const Icon(Icons.workspace_premium, color: Colors.amber),
              title: Text(name),
              subtitle: Text(name == 'Эверест'
                  ? 'Открыть тренировку · 1–4 классы'
                  : 'Материалы готовятся и проходят проверку'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                if (name == 'Эверест') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const EverestEnvironmentScreen(),
                    ),
                  );
                  return;
                }
                showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(name),
                    content: const Text(
                      'Задания этого направления будут добавлены после проверки источников и учебных материалов.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Понятно'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
