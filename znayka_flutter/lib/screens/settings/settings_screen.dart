import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/game_sx.dart';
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
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        children: [
          const GameHeader(
            title: 'Настройки обучения',
            subtitle: 'Настрой Знайку под свой учебный план.',
            color: Color(0xFF287FC4),
            icon: Icons.settings_rounded,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 640,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GameTile(
                      color: Colors.white,
                      padding: const EdgeInsets.all(16),
                      child: Row(children: [
                        const Icon(Icons.school_rounded,
                            color: AppTheme.blue),
                        const SizedBox(width: 12),
                        const Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              FitTitle('Мой класс',
                                  fontSize: 17,
                                  color: AppTheme.navy,
                                  textAlign: TextAlign.left,
                                  maxLines: 1),
                              SizedBox(height: 2),
                              Text(
                                  'Предметы, задания и олимпиады обновятся сразу',
                                  style: TextStyle(
                                      fontSize: 12, color: AppTheme.muted)),
                            ])),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                              color: const Color(0xFFF3F8FF),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: const Color(0xFFDCE7F5))),
                          child: DropdownButton<int>(
                            value: _schoolClass,
                            underline: const SizedBox.shrink(),
                            icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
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
                                    value: grade,
                                    child: Text('$grade класс')),
                            ],
                            onChanged: (value) {
                              if (value != null) _setClass(value);
                            },
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    const GameTile(
                      color: Color(0xFFEAF4FF),
                      padding: EdgeInsets.all(14),
                      child: Row(children: [
                        Icon(Icons.menu_book_rounded,
                            color: AppTheme.blue, size: 30),
                        SizedBox(width: 12),
                        Expanded(
                            child: FitTitle('Программа обучения',
                                fontSize: 19,
                                color: AppTheme.navy,
                                textAlign: TextAlign.left,
                                maxLines: 1)),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    GameTile(
                      color: Colors.white,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _curriculumOption('Русская программа',
                              'Учебные материалы на русском языке'),
                          const Divider(height: 1, indent: 16, endIndent: 16),
                          _curriculumOption('Татарская программа',
                              'Татарский язык и литература'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GameTile(
                      color: Colors.white,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.volume_up_rounded,
                              size: 27, color: AppTheme.blue),
                          const SizedBox(width: 12),
                          const Expanded(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FitTitle('Голосовой помощник',
                                  fontSize: 16,
                                  color: AppTheme.navy,
                                  textAlign: TextAlign.left,
                                  maxLines: 1),
                              SizedBox(height: 2),
                              Text('Озвучивание заданий и подсказок',
                                  style: TextStyle(
                                      fontSize: 12, color: AppTheme.muted)),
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
                    const SizedBox(height: 14),
                    const FitTitle('Семья и приложение',
                        fontSize: 19,
                        color: AppTheme.navy,
                        textAlign: TextAlign.left,
                        maxLines: 1),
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
                      child: const Row(
                        children: [
                          Icon(Icons.shield_rounded, color: AppTheme.blue),
                          SizedBox(width: 12),
                          Expanded(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FitTitle('Родительский контроль',
                                  fontSize: 16,
                                  color: AppTheme.navy,
                                  textAlign: TextAlign.left,
                                  maxLines: 1),
                              SizedBox(height: 2),
                              Text('Лимит времени и доступность игр',
                                  style: TextStyle(
                                      fontSize: 12, color: AppTheme.muted)),
                            ],
                          )),
                          Icon(Icons.chevron_right_rounded,
                              color: AppTheme.muted),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    GameTile(
                        color: const Color(0xFFEAF3FF),
                        padding: const EdgeInsets.all(14),
                        child: const Row(children: [
                          Expanded(
                              child: FitTitle(
                                  'Нужна подсказка? Робот Знайка всегда рядом!',
                                  fontSize: 15,
                                  color: AppTheme.navy,
                                  textAlign: TextAlign.left)),
                        ])),
                    const SizedBox(height: 12),
                    const GameTile(
                      color: Colors.white,
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.info_rounded, color: AppTheme.blue),
                          SizedBox(width: 12),
                          Expanded(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FitTitle('О приложении',
                                  fontSize: 16,
                                  color: AppTheme.navy,
                                  textAlign: TextAlign.left,
                                  maxLines: 1),
                              SizedBox(height: 2),
                              Text('Знайка • Flutter • версия 1.0.0',
                                  style: TextStyle(
                                      fontSize: 12, color: AppTheme.muted)),
                            ],
                          )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _curriculumOption(String value, String subtitle) {
    final selected = _curriculum == value;
    return InkWell(
      onTap: () => _setCurriculum(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Radio<String>(
              value: value,
              groupValue: _curriculum,
              onChanged: (v) {
                if (v != null) _setCurriculum(v);
              },
              activeColor: AppTheme.blue,
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FitTitle(value,
                    fontSize: 16,
                    color: AppTheme.navy,
                    textAlign: TextAlign.left,
                    maxLines: 1),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.muted)),
              ],
            )),
            if (selected)
              const Icon(Icons.check_circle,
                  color: AppTheme.blue, size: 20),
          ],
        ),
      ),
    );
  }
}
