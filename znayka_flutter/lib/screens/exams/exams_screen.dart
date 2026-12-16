import 'package:flutter/material.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/game_sx.dart';
import '../../core/widgets/graphic_assets.dart';
import '../../core/widgets/wow_motion.dart';
import '../../data/school_program.dart';

/// Экран экзаменов без прокрутки: заголовок, селектор класса
/// и фиксированная сетка предметов своей итоговой проверки.
class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key, required this.schoolClass});

  final int schoolClass;

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  late int _schoolClass = widget.schoolClass;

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

  String get _examTitle {
    if (_schoolClass == 9) return 'Подготовка к ОГЭ';
    if (_schoolClass == 11) return 'Подготовка к ЕГЭ';
    if (_schoolClass == 4 ||
        _schoolClass == 5 ||
        _schoolClass == 6 ||
        _schoolClass == 7 ||
        _schoolClass == 8) {
      return 'Подготовка к ВПР';
    }
    return 'Итоговая диагностика';
  }

  /// Предметы итоговой проверки берутся из единого словаря программы:
  /// для 9/11 классов вместо «Математики» показываются Алгебра и Геометрия.
  List<String> get _subjects {
    if (_schoolClass == 9 || _schoolClass == 11) {
      return const ['Русский язык', 'Алгебра', 'Геометрия'];
    }
    final titles = SchoolProgram.subjectsForClass(_schoolClass)
        .map((subject) => subject.title)
        .toSet();
    final result = <String>['Русский язык'];
    if (titles.contains('Математика')) result.add('Математика');
    if (_schoolClass <= 4 && titles.contains('Окружающий мир')) {
      result.add('Окружающий мир');
    }
    return result;
  }

  static const _examColors = <Color>[
    Color(0xFF2E7CD6),
    Color(0xFFFF9F2E),
    Color(0xFF8B5CF6),
    Color(0xFF2FBF71),
  ];

  @override
  Widget build(BuildContext context) {
    final subjects = _subjects;
    return SkyBackground(
        child: Scaffold(
      key: const ValueKey('exams-screen'),
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Экзамены'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF173B70),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          children: [
            const GameHeader(
              title: 'Готовься уверенно',
              subtitle:
                  'Выбери класс и посмотри, к какой итоговой проверке готовиться.',
              color: Color(0xFF287EDC),
              asset: 'assets/pixar_fresh/subj_math.png',
              icon: Icons.assignment_rounded,
            ),
            const SizedBox(height: 10),
            const Text(
              'Подготовься к ОГЭ, ЕГЭ и ВПР по своему классу.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppTheme.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.border),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x18315B91),
                      blurRadius: 10,
                      offset: Offset(0, 3)),
                ],
              ),
              child: Row(children: [
                const Icon(Icons.school_rounded, color: AppTheme.blue),
                const SizedBox(width: 10),
                const Expanded(
                  child: FitTitle('Мой класс',
                      fontSize: 17,
                      color: AppTheme.navy,
                      textAlign: TextAlign.left,
                      maxLines: 1),
                ),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 170),
                    child: DropdownButton<int>(
                      key: const ValueKey('exam-class-selector'),
                      value: _schoolClass,
                      underline: const SizedBox.shrink(),
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF367EC7)),
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF263746)),
                      items: [
                        for (var grade = 1; grade <= 11; grade++)
                          DropdownMenuItem(
                            value: grade,
                            child: Text('$grade класс'),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) _setClass(value);
                      },
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: FitTitle(
                _examTitle,
                key: const ValueKey('exam-type-title'),
                fontSize: 23,
                color: const Color(0xFF173B70),
                textAlign: TextAlign.left,
                maxLines: 1,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: FixedCardGrid(
                columns: subjects.length == 1 ? 1 : 2,
                spacing: 12,
                children: [
                  for (var i = 0; i < subjects.length; i++)
                    GameTile(
                      color: _examColors[i % _examColors.length],
                      padding: const EdgeInsets.all(16),
                      onTap: () => _showSubjectInfo(subjects[i]),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: 300,
                          height: 220,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .24),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: Colors.white.withValues(alpha: .8),
                                      width: 1.6),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: GraphicImage(
                                      subjectAssetPath(subjects[i]) ??
                                          'assets/pixar_fresh/subj_math.png',
                                      width: 34,
                                      height: 34,
                                      fallbackIcon: Icons.menu_book_rounded,
                                      fallbackColor: Colors.white),
                                ),
                              ),
                              const Spacer(),
                              FitTitle(subjects[i],
                                  fontSize: 20, textAlign: TextAlign.left),
                              const SizedBox(height: 5),
                              Text(
                                'Материалы и тренировочные варианты',
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: .92),
                                    fontSize: 12,
                                    height: 1.3,
                                    fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 8),
                              const GameStars(filled: 3, fontSize: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const GameTile(
              color: Color(0xFFFFF5DF),
              padding: EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: Color(0xFF9A6814)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Официальные варианты и критерии оценки будут добавляться после проверки актуальных требований и источников. Этот раздел не выдаёт демонстрационные материалы за официальные экзаменационные задания.',
                      style: TextStyle(
                        color: Color(0xFF795719),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ));
  }

  void _showSubjectInfo(String subject) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        child: Container(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .85),
          padding: const EdgeInsets.all(22),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FitTitle(subject,
                  fontSize: 22,
                  color: const Color(0xFF173B70),
                  textAlign: TextAlign.left),
              const SizedBox(height: 8),
              Text('Класс: $_schoolClass • $_examTitle'),
              const SizedBox(height: 12),
              const Text(
                'Раздел подготовки создан. Наполнение проверенными заданиями, критериями и вариантами будет подключаться отдельными наборами материалов.',
                style: TextStyle(height: 1.4),
              ),
              const SizedBox(height: 16),
              ClayButton(
                color: AppTheme.blue,
                foregroundColor: Colors.white,
                borderRadius: 18,
                padding: const EdgeInsets.symmetric(vertical: 14),
                minSize: const Size(48, 48),
                onPressed: () => Navigator.pop(context),
                child: const Text('Понятно',
                    style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
