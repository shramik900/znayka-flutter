import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/theme/app_theme.dart';
import '../parent/parent_screen.dart';
import '../../data/school_program.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _voice = SaveManager.instance.voiceEnabled;
  late String _curriculum = SaveManager.instance.curriculum;
  late int _schoolClass = SaveManager.instance.schoolClass;

  @override
  void initState() {
    super.initState();
    SaveManager.instance.addListener(_onSaveChanged);
  }

  @override
  void dispose() {
    SaveManager.instance.removeListener(_onSaveChanged);
    super.dispose();
  }

  void _onSaveChanged() {
    if (!mounted) return;
    final current = SaveManager.instance.schoolClass;
    if (current != _schoolClass) setState(() => _schoolClass = current);
  }

  Future<void> _setClass(int value) async {
    await SaveManager.instance.setSchoolClass(value);
    if (mounted) setState(() => _schoolClass = value);
  }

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
              style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.navy)),
          const SizedBox(height: 5),
          const Text('Настрой Знайку под свой учебный план.',
              style: TextStyle(color: AppTheme.muted)),
          const SizedBox(height: 16),
          ClayCard(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              const Icon(Icons.school_rounded, color: AppTheme.blue),
              const SizedBox(width: 12),
              const Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Мой класс',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.navy)),
                    SizedBox(height: 2),
                    Text('Предметы, задания и олимпиады обновятся сразу',
                        style: TextStyle(fontSize: 12, color: AppTheme.muted)),
                  ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                    color: const Color(0xFFF3F8FF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFDCE7F5))),
                child: DropdownButton<int>(
                  value: _schoolClass,
                  underline: const SizedBox.shrink(),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF367EC7)),
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF263746)),
                  items: [
                    for (var grade = SchoolProgram.minClass;
                        grade <= SchoolProgram.maxClass;
                        grade++)
                      DropdownMenuItem(
                          value: grade, child: Text('$grade класс')),
                  ],
                  onChanged: (value) {
                    if (value != null) _setClass(value);
                  },
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          ClayCard(
            color: const Color(0xFFEAF4FF),
            child: const Row(children: [
              Icon(Icons.menu_book_rounded, color: AppTheme.blue, size: 30),
              SizedBox(width: 12),
              Expanded(
                  child: Text('Программа обучения',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.navy))),
            ]),
          ),
          const SizedBox(height: 8),
          ClayCard(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () => _setCurriculum('Русская программа'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Radio<String>(
                          value: 'Русская программа',
                          groupValue: _curriculum,
                          onChanged: (value) {
                            if (value != null) _setCurriculum(value);
                          },
                          activeColor: AppTheme.blue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Русская программа',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 15)),
                            const SizedBox(height: 2),
                            const Text('Учебные материалы на русском языке',
                                style: TextStyle(
                                    fontSize: 12, color: AppTheme.muted)),
                          ],
                        )),
                        if (_curriculum == 'Русская программа')
                          const Icon(Icons.check_circle,
                              color: AppTheme.blue, size: 20),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                InkWell(
                  onTap: () => _setCurriculum('Татарская программа'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Radio<String>(
                          value: 'Татарская программа',
                          groupValue: _curriculum,
                          onChanged: (value) {
                            if (value != null) _setCurriculum(value);
                          },
                          activeColor: AppTheme.blue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Татарская программа',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 15)),
                            const SizedBox(height: 2),
                            const Text('Татарский язык и литература',
                                style: TextStyle(
                                    fontSize: 12, color: AppTheme.muted)),
                          ],
                        )),
                        if (_curriculum == 'Татарская программа')
                          const Icon(Icons.check_circle,
                              color: AppTheme.blue, size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ClayCard(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.volume_up_rounded,
                    size: 27, color: AppTheme.blue),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Голосовой помощник',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 2),
                    const Text('Озвучивание заданий и подсказок',
                        style: TextStyle(fontSize: 12, color: AppTheme.muted)),
                  ],
                )),
                Switch(
                  value: _voice,
                  onChanged: _setVoice,
                  activeColor: AppTheme.blue,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Семья и приложение',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.navy)),
          const SizedBox(height: 8),
          GlassCard(
            key: const ValueKey('open-parent-controls'),
            padding: const EdgeInsets.all(16),
            borderRadius: 24,
            opacity: 0.7,
            blur: 12,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ParentScreen(),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_rounded, color: AppTheme.blue),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Родительский контроль',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 2),
                    const Text('Лимит времени и доступность игр',
                        style: TextStyle(fontSize: 12, color: AppTheme.muted)),
                  ],
                )),
                const Icon(Icons.chevron_right_rounded, color: AppTheme.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ClayCard(
              color: const Color(0xFFEAF3FF),
              child: Row(children: [
                const Expanded(
                    child: Text('Нужна подсказка? Робот Знайка всегда рядом!',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.navy))),
                ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset('assets/images/3d/robot_white.png',
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.smart_toy_rounded,
                            color: AppTheme.blue,
                            size: 34)))
              ])),
          const SizedBox(height: 12),
          ClayCard(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.info_rounded, color: AppTheme.blue),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('О приложении',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 2),
                    const Text('Знайка • Flutter • версия 1.0.0',
                        style: TextStyle(fontSize: 12, color: AppTheme.muted)),
                  ],
                )),
              ],
            ),
          ),
        ],
      );
}
