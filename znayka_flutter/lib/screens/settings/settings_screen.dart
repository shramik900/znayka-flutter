import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/services/save_manager.dart';

const _settingsNavy = Color(0xFF102B68);
const _settingsBlue = Color(0xFF176DE8);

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

  Widget _panel({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      decoration: BoxDecoration(
        color: const Color(0xF5FFFFFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFFFFF), width: 1.8),
        boxShadow: const [
          BoxShadow(color: Color(0x26345B91), blurRadius: 18, offset: Offset(0, 7)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF39B9FF), _settingsBlue]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 21),
            ),
            const SizedBox(width: 11),
            Expanded(child: Text(title, style: const TextStyle(
              color: _settingsNavy, fontSize: 19, fontWeight: FontWeight.w900,
            ))),
          ]),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final horizontal = constraints.maxWidth > 900 ? 28.0 : 14.0;
      return ListView(
        padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 28),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 14),
                  child: Text('Настройки Знайки', style: TextStyle(
                    color: _settingsNavy, fontSize: 25, fontWeight: FontWeight.w900,
                    shadows: [Shadow(color: Colors.white, blurRadius: 10)],
                  )),
                ),
                _panel(
                  title: 'Программа обучения',
                  icon: Icons.menu_book_rounded,
                  children: [
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      activeColor: _settingsBlue,
                      value: 'Русская программа',
                      groupValue: _curriculum,
                      title: const Text('Русская программа', style: TextStyle(color: _settingsNavy, fontWeight: FontWeight.w800)),
                      onChanged: (value) async {
                        if (value == null) return;
                        await SaveManager.instance.setCurriculum(value);
                        if (mounted) setState(() => _curriculum = value);
                      },
                    ),
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      activeColor: _settingsBlue,
                      value: 'Татарская программа',
                      groupValue: _curriculum,
                      title: const Text('Татарская программа', style: TextStyle(color: _settingsNavy, fontWeight: FontWeight.w800)),
                      onChanged: (value) async {
                        if (value == null) return;
                        await SaveManager.instance.setCurriculum(value);
                        if (mounted) setState(() => _curriculum = value);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: _settingsBlue,
                      value: _voice,
                      title: const Text('Голосовой помощник', style: TextStyle(color: _settingsNavy, fontWeight: FontWeight.w800)),
                      subtitle: const Text('Озвучивание заданий и подсказок', style: TextStyle(color: Color(0xFF526987))),
                      secondary: const Icon(Icons.volume_up_rounded, color: _settingsBlue),
                      onChanged: (value) async {
                        await SaveManager.instance.setVoiceEnabled(value);
                        if (mounted) setState(() => _voice = value);
                      },
                    ),
                  ],
                ),
                _panel(
                  title: 'Сохранность данных',
                  icon: Icons.cloud_done_rounded,
                  children: [
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.backup_outlined, color: _settingsBlue),
                      title: Text('Резервная копия прогресса', style: TextStyle(color: _settingsNavy, fontWeight: FontWeight.w800)),
                      subtitle: Text(
                        'Сохраняет класс, звёзды, ошибки, освоенные темы и настройки. Копия содержит только данные Знайки.',
                        style: TextStyle(color: Color(0xFF526987), height: 1.35),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.copy_all_rounded, color: _settingsBlue),
                      title: const Text('Создать и скопировать копию', style: TextStyle(color: _settingsNavy, fontWeight: FontWeight.w800)),
                      subtitle: const Text('Скопировать JSON в буфер обмена', style: TextStyle(color: Color(0xFF526987))),
                      onTap: _copyBackup,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.restore_rounded, color: _settingsBlue),
                      title: const Text('Восстановить из копии', style: TextStyle(color: _settingsNavy, fontWeight: FontWeight.w800)),
                      subtitle: const Text('Вставить ранее скопированный JSON', style: TextStyle(color: Color(0xFF526987))),
                      onTap: _restoreBackup,
                    ),
                  ],
                ),
                _panel(
                  title: 'Родительский контроль',
                  icon: Icons.shield_rounded,
                  children: const [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.family_restroom_rounded, color: _settingsBlue),
                      title: Text('Семейные настройки', style: TextStyle(color: _settingsNavy, fontWeight: FontWeight.w800)),
                      subtitle: Text('Настройки и семейная синхронизация — следующий этап', style: TextStyle(color: Color(0xFF526987))),
                    ),
                  ],
                ),
                _panel(
                  title: 'О приложении',
                  icon: Icons.info_rounded,
                  children: const [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.school_rounded, color: _settingsBlue),
                      title: Text('Знайка', style: TextStyle(color: _settingsNavy, fontWeight: FontWeight.w800)),
                      subtitle: Text('Flutter • версия 1.0.0', style: TextStyle(color: Color(0xFF526987))),
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ],
      );
    },
  );
}
