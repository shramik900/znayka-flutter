import 'package:flutter/material.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/screens/quiz_screen.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';

class ExamItem {
  final String title;
  final String fullName;
  final String subjects;
  final String grade;
  final String subjectId;
  final String asset;
  final Gradient gradient;
  final Color color;

  const ExamItem({
    required this.title,
    required this.fullName,
    required this.subjects,
    required this.grade,
    required this.subjectId,
    required this.asset,
    required this.gradient,
    required this.color,
  });
}

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  static const List<ExamItem> _exams = [
    ExamItem(
      title: 'ОГЭ',
      fullName: 'Основной государственный экзамен',
      subjects: 'Русский язык и математика',
      grade: '9 класс',
      subjectId: 'math',
      asset: 'assets/images/subj_math.png',
      gradient: AppTheme.sapphireGradient,
      color: Color(0xFF2B8CFF),
    ),
    ExamItem(
      title: 'ЕГЭ',
      fullName: 'Единый государственный экзамен',
      subjects: 'Русский язык и математика',
      grade: '11 класс',
      subjectId: 'russian',
      asset: 'assets/images/subj_rus.png',
      gradient: AppTheme.purpleGradient,
      color: Color(0xFF7C4DFF),
    ),
    ExamItem(
      title: 'ВПР',
      fullName: 'Всероссийская проверочная работа',
      subjects: 'Окружающий мир и литература',
      grade: '4–8 классы',
      subjectId: 'env',
      asset: 'assets/images/subj_env.png',
      gradient: AppTheme.greenGradient,
      color: Color(0xFF1FC96B),
    ),
    ExamItem(
      title: 'Итоговое сочинение',
      fullName: 'Творческая работа по литературе',
      subjects: 'Литература и русский язык',
      grade: '11 класс',
      subjectId: 'literature',
      asset: 'assets/images/subj_lit.png',
      gradient: AppTheme.orangeGradient,
      color: Color(0xFFFF8A1F),
    ),
  ];

  void _startExam(ExamItem exam) {
    final subject = SubjectsData.byId(exam.subjectId);
    final lesson = subject.grades.first.lessons.first;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(subject: subject, lesson: lesson),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlossyAppBar(title: 'Экзамены'),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, GlossyAppBar.heightFor(context) + 8, 8, 8),
            child: LayoutBuilder(
              builder: (context, c) {
                final isLandscape = c.maxWidth > c.maxHeight;
                final headerH = (c.maxHeight * 0.18).clamp(54.0, 96.0);
                return Column(
                  children: [
                    SizedBox(
                      height: headerH,
                      child: _ExamsHeader(height: headerH),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: FittedGrid(
                        itemCount: _exams.length,
                        crossAxisCount: isLandscape ? 2 : 2,
                        spacing: 7,
                        itemBuilder: (context, i) => _ExamCard(
                          exam: _exams[i],
                          onStart: () => _startExam(_exams[i]),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ExamsHeader extends StatelessWidget {
  final double height;
  const _ExamsHeader({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.headerGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.8),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: Row(
        children: [
          Image.asset('assets/images/icon_chest.png', height: height - 14, fit: BoxFit.contain),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Готовься к экзаменам!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Тренируйся, проверяй себя и достигай цели!',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
                ),
                child: const Text(
                  '100 баллов',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  final ExamItem exam;
  final VoidCallback onStart;

  const _ExamCard({required this.exam, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.all(9),
      radius: 22,
      gradient: exam.gradient,
      onTap: onStart,
      child: LayoutBuilder(
        builder: (context, c) {
          return Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: (c.maxHeight * 0.42).clamp(34.0, 76.0),
                      height: (c.maxHeight * 0.42).clamp(34.0, 76.0),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.65),
                          width: 1.5,
                        ),
                      ),
                      padding: const EdgeInsets.all(5),
                      child: Image.asset(exam.asset, fit: BoxFit.contain),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              exam.title,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Color(0x88000000),
                                    blurRadius: 3,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              exam.fullName,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${exam.subjects} • ${exam.grade}',
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow_rounded, size: 16, color: exam.color),
                      const SizedBox(width: 2),
                      Text(
                        'Начать',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.darken(exam.color, 0.12),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.arrow_forward_rounded, size: 15, color: exam.color),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
