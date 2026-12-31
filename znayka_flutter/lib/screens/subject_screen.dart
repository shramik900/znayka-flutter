import 'package:flutter/material.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/models/subject_model.dart';
import 'package:znayka/screens/lesson_screen.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/theme/znayka_theme.dart';
import 'package:znayka/widgets/arcade_button.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/progress_indicator.dart';
import 'package:znayka/widgets/safe_3d_asset.dart';
import 'package:znayka/widgets/znayka_3d_ui.dart';
import 'package:znayka/widgets/znayka_scaffold.dart';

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

    return ZnaykaScaffold(
      appBar: null,
      body: LayoutBuilder(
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
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: AppTheme.gradientForColor(subject.color),
        boxShadow: ZnaykaTheme.glassShadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Subject icon / art with Safe3DAsset fallback
            Center(
              child: Safe3DAsset(
                path: subject.icon,
                fallbackIcon: Icons.subject,
                size: 120,
                glowColor: subject.color,
              ),
            ),
            // Title overlay at bottom
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    subject.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Color(0x88000000),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                ],
              ),
            ),
          ],
        ),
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
    return Container(
      decoration: BoxDecoration(
        color: ZnaykaTheme.glassFill,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ZnaykaTheme.glassBorder),
        boxShadow: ZnaykaTheme.glassShadows,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Тема: ${lesson.title}',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: ZnaykaTheme.textDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
            const SizedBox(height: 6),
            Text(
              lesson.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: ZnaykaTheme.textDark,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgress3D(
              progress: 0.36,
              height: 8,
              progressColor: subject.color,
            ),
            const SizedBox(height: 8),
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
                              child: Text(
                                topic.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: ZnaykaTheme.textDark,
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
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 18),
                const SizedBox(width: 3),
                Text(
                  '${lesson.questions.length} заданий',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: ZnaykaTheme.textDark,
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
                    color: ZnaykaTheme.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Arcade3DButton(
              label: 'Начать урок',
              gradient: AppTheme.greenGradient,
              height: 42,
              icon: Icons.play_arrow_rounded,
              onTap: onStart,
            ),
          ],
        ),
      ),
    );
  }
}