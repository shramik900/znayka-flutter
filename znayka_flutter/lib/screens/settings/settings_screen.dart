import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/theme/app_theme.dart';
import '../parent/parent_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _voice = SaveManager.instance.voiceEnabled;
  late String _curriculum = SaveManager.instance.curriculum;

  Future<void> _setCurriculum(String value) async {
    await SaveManager.instance.setCurriculum(value);
    if (mounted) setState(() => _curriculum = value);
  }

  Future<void> _setVoice(bool value) async {
    await SaveManager.instance.setVoiceEnabled(value);
    if (mounted) setState(() => _voice = value);
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
    children: [
      const Text('Настройки обучения',
        style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: AppTheme.navy)),
      const SizedBox(height: 5),
      const Text('Настрой Знайку под свой учебный план.',
        style: TextStyle(color: AppTheme.muted)),
      const SizedBox(height: 16),
      ClayCard(
        color: const Color(0xFFEAF4FF),
        child: const Row(children: [
          Icon(Icons.menu_book_rounded, color: AppTheme.blue, size: 30),
          SizedBox(width: 12),
          Expanded(child: Text('Программа обучения',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.navy))),
        ]),
      ),
      const SizedBox(height: 8),
      Card(child: Column(children: [
        RadioListTile<String>(
          value: 'Русская программа',
          groupValue: _curriculum,
          title: const Text('Русская программа'),
          subtitle: const Text('Учебные материалы на русском языке'),
          onChanged: (value) { if (value != null) _setCurriculum(value); },
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
        RadioListTile<String>(
          value: 'Татарская программа',
          groupValue: _curriculum,
          title: const Text('Татарская программа'),
          subtitle: const Text('Татарский язык и литература'),
          onChanged: (value) { if (value != null) _setCurriculum(value); },
        ),
      ])),
      const SizedBox(height: 16),
      Card(child: SwitchListTile(
        value: _voice,
        title: const Text('Голосовой помощник', style: TextStyle(fontWeight: FontWeight.w800)),
        subtitle: const Text('Озвучивание заданий и подсказок'),
        secondary: const Icon(Icons.volume_up_rounded, size: 27),
        onChanged: _setVoice,
      )),
      const SizedBox(height: 16),
      const Text('Семья и приложение',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.navy)),
      const SizedBox(height: 8),
      Card(
        child: ListTile(
          key: const ValueKey('open-parent-controls'),
          leading: const Icon(Icons.shield_rounded),
          title: const Text('Родительский контроль',
              style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: const Text('Лимит времени и доступность игр'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ParentScreen(),
            ),
          ),
        ),
      ),
      Card(child: const ListTile(
        leading: Icon(Icons.info_rounded),
        title: Text('О приложении', style: TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('Знайка • Flutter • версия 1.0.0'),
      )),
    ],
  );
}
