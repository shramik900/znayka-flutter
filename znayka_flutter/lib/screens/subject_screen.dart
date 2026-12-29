import 'package:flutter/material.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/models/subject_model.dart';
import 'package:znayka/screens/lesson_screen.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';
import 'package:znayka/widgets/progress_indicator.dart';

class SubjectScreen extends StatelessWidget {
  final Subject subject;
  final int gradeGroup;

  const SubjectScreen({
    super.key,
    required this.subject,
    this.gradeGroup = 0,
  });

  @override
  Widget build(BuildContext context) {
    final lesson = subject.grades.first.lessons.first;
    final topics = SubjectsData.topicsFor(subject.id);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlossyAppBar(title: subject.name),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(10, GlossyAppBar.heightFor(context) + 8, 10, 10),
            child: LayoutBuilder(
              builder: (context, c) {
                final isLandscape = c.maxWidth > c.maxHeight;
                if (isLandscape) {
                  return Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: _SubjectHero(
                          subject: subject,
                          gradeGroup: gradeGroup,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 6,
                        child: _LessonStartCard(
                          subject: subject,
                          lesson: lesson,
                          topics: topics,
                          onStart: () => _openLesson(context, lesson),
                        ),
                      ),
                    ],
                  );
                }
                return Column(
                  children: [
                    Expanded(
                      flex: 4,
                      child: _SubjectHero(
                        subject: subject,
                        gradeGroup: gradeGroup,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      flex: 6,
                      child: _LessonStartCard(
                        subject: subject,
                        lesson: lesson,
                        topics: topics,
                        onStart: () => _openLesson(context, lesson),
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

  void _openLesson(BuildContext context, Lesson lesson) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LessonScreen(
          subject: subject,
          lesson: lesson,
          gradeGroup: gradeGroup,
        ),
      ),
    );
  }
}

class _SubjectHero extends StatelessWidget {
  final Subject subject;
  final int gradeGroup;

  const _SubjectHero({required this.subject, required this.gradeGroup});

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.all(12),
      gradient: AppTheme.gradientForColor(subject.color),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Image.asset(
                subject.icon, 
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      color: subject.color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.subject,
                      size: 80,
                      color: subject.color,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              subject.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                shadows: [Shadow(color: Color(0x88000000), blurRadius: 4)],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.55),
                width: 1,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${SubjectsData.gradeLabel(gradeGroup)} • '
                '${SubjectsData.topicCountForGrade(gradeGroup)} тем',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonStartCard extends StatelessWidget {
  final Subject subject;
  final Lesson lesson;
  final List<LessonTopicInfo> topics;
  final VoidCallback onStart;

  const _LessonStartCard({
    required this.subject,
    required this.lesson,
    required this.topics,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Тема: ${lesson.title}',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: AppTheme.gradientForColor(subject.color),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${topics.length} тем',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            lesson.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMuted,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          LinearProgress3D(
            progress: 0.36,
            height: 8,
            progressColor: subject.color,
          ),
          const SizedBox(height: 7),
          Expanded(
            child: Column(
              children: List.generate(topics.length, (i) {
                final topic = topics[i];
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFCDE8FF),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: subject.color.withValues(alpha: 0.14),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppTheme.gradientForColor(subject.color),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                topic.title,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.textDark,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(topic.icon, size: 18, color: subject.color),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 18),
                const SizedBox(width: 3),
                Text(
                  '${lesson.questions.length} заданий',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.monetization_on_rounded,
                    color: Color(0xFFFFB300), size: 18),
                const SizedBox(width: 3),
                Text(
                  '+${lesson.coinsReward} монет',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 42,
            child: Button3D(
              text: 'Начать урок',
              icon: Icons.play_arrow_rounded,
              trailingIcon: Icons.arrow_forward_rounded,
              gradient: AppTheme.greenGradient,
              fontSize: 15,
              onPressed: onStart,
            ),
          ),
        ],
      ),
    );
  }
}
