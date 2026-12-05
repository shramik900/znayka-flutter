import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/services/save_manager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _voice = SaveManager.instance.voiceEnabled;
  String _curriculum = SaveManager.instance.curriculum;

  Future<void> _copyBackup() async {
    final backup = await SaveManager.instance.exportBackup();
    await Clipboard.setData(ClipboardData(text: backup));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Резервная копия скопирована')),
    );
  }

  Future<void> _restoreBackup() async {
    final controller = TextEditingController();
    final source = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Восстановить прогресс'),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: controller,
            minLines: 5,
            maxLines: 10,
            decoration: const InputDecoration(
              hintText: 'Вставь сюда текст резервной копии',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Восстановить'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (source == null || source.trim().isEmpty || !mounted) return;

    try {
      final count = await SaveManager.instance.restoreBackup(source);
      if (!mounted) return;
      setState(() {
        _voice = SaveManager.instance.voiceEnabled;
        _curriculum = SaveManager.instance.curriculum;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Восстановлено параметров: $count')),
      );
    } on FormatException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Копия не восстановлена: ${error.message}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось восстановить копию')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Программа обучения',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
          ),
          RadioListTile<String>(
            value: 'Русская программа',
            groupValue: _curriculum,
            title: const Text('Русская программа'),
            onChanged: (value) async {
              if (value == null) return;
              await SaveManager.instance.setCurriculum(value);
              if (mounted) setState(() => _curriculum = value);
            },
          ),
          RadioListTile<String>(
            value: 'Татарская программа',
            groupValue: _curriculum,
            title: const Text('Татарская программа'),
            onChanged: (value) async {
              if (value == null) return;
              await SaveManager.instance.setCurriculum(value);
              if (mounted) setState(() => _curriculum = value);
            },
          ),
          SwitchListTile(
            value: _voice,
            title: const Text('Голосовой помощник'),
            secondary: const Icon(Icons.volume_up),
            onChanged: (value) async {
              await SaveManager.instance.setVoiceEnabled(value);
              if (mounted) setState(() => _voice = value);
            },
          ),
          const Divider(height: 28),
          const Text(
            'Сохранность данных',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
          ),
          const ListTile(
            leading: Icon(Icons.backup_outlined),
            title: Text('Резервная копия прогресса'),
            subtitle: Text(
              'Сохраняет класс, звёзды, ошибки, освоенные темы и настройки. '
              'Копия содержит только данные Знайки.',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.copy_all_rounded),
            title: const Text('Создать и скопировать копию'),
            subtitle: const Text('Скопировать JSON в буфер обмена'),
            onTap: _copyBackup,
          ),
          ListTile(
            leading: const Icon(Icons.restore_rounded),
            title: const Text('Восстановить из копии'),
            subtitle: const Text('Вставить ранее скопированный JSON'),
            onTap: _restoreBackup,
          ),
          const Divider(height: 28),
          const ListTile(
            leading: Icon(Icons.shield_outlined),
            title: Text('Родительский контроль'),
            subtitle: Text('Настройки и семейная синхронизация — следующий этап'),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('О приложении'),
            subtitle: Text('Знайка • Flutter • версия 1.0.0'),
          ),
        ],
      );
}
