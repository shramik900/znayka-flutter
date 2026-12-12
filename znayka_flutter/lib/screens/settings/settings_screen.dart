import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/clay_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _voice = SaveManager.instance.voiceEnabled;
  String _curriculum = SaveManager.instance.curriculum;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        final horizontalPadding = constraints.maxWidth >= 900 ? 28.0 : 16.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(horizontalPadding, 18, horizontalPadding, 28),
          children: [
            const Text(
              'Настройки Знайки',
              style: TextStyle(
                color: ZnaykaTokens.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Настрой обучение, язык и удобство занятий.',
              style: TextStyle(color: ZnaykaTokens.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 18),
            _SettingsSection(
              title: 'Программа обучения',
              subtitle: 'Выбери учебную программу',
              icon: Icons.menu_book_rounded,
              child: Column(
                children: [
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    value: 'Русская программа',
                    groupValue: _curriculum,
                    title: const Text('Русская программа', style: TextStyle(fontWeight: FontWeight.w800)),
                    onChanged: (value) async {
                      if (value == null) return;
                      await SaveManager.instance.setCurriculum(value);
                      if (mounted) setState(() => _curriculum = value);
                    },
                  ),
                  const Divider(height: 1, color: ZnaykaTokens.borderSubtle),
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    value: 'Татарская программа',
                    groupValue: _curriculum,
                    title: const Text('Татарская программа', style: TextStyle(fontWeight: FontWeight.w800)),
                    onChanged: (value) async {
                      if (value == null) return;
                      await SaveManager.instance.setCurriculum(value);
                      if (mounted) setState(() => _curriculum = value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _SettingsSection(
              title: 'Звук и озвучивание',
              subtitle: 'Управляй голосовыми подсказками',
              icon: Icons.volume_up_rounded,
              child: SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _voice,
                title: const Text('Голосовой помощник', style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: const Text('Озвучивать инструкции и задания'),
                onChanged: (value) async {
                  await SaveManager.instance.setVoiceEnabled(value);
                  if (mounted) setState(() => _voice = value);
                },
              ),
            ),
            const SizedBox(height: 14),
            _SettingsSection(
              title: 'Для родителей',
              subtitle: 'Безопасность и семейные настройки',
              icon: Icons.family_restroom_rounded,
              child: const Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.timer_outlined, color: ZnaykaTokens.brandBlue),
                    title: Text('Лимит экранного времени', style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('Настройка времени занятий будет доступна в родительском кабинете.'),
                  ),
                  Divider(height: 1, color: ZnaykaTokens.borderSubtle),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.cloud_sync_rounded, color: ZnaykaTokens.brandBlue),
                    title: Text('Семейная синхронизация', style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('Синхронизация прогресса между устройствами.'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _SettingsSection(
              title: 'О приложении',
              subtitle: 'Информация о Знайке',
              icon: Icons.auto_awesome_rounded,
              child: const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.school_rounded, color: ZnaykaTokens.brandBlue),
                title: Text('Знайка', style: TextStyle(fontWeight: FontWeight.w900)),
                subtitle: Text('Образовательное приложение · Flutter'),
              ),
            ),
            if (!compact) const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      color: Colors.white,
      radius: ZnaykaTokens.radiusLarge,
      depth: 4,
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: ZnaykaTokens.brandBlue, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ZnaykaTokens.textPrimary)),
                    const SizedBox(height: 3),
                    Text(subtitle, style: const TextStyle(fontSize: 12, color: ZnaykaTokens.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
