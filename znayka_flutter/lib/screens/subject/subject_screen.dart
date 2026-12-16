import 'package:flutter/material.dart';
import '../../core/widgets/game_sx.dart';
import '../../core/widgets/graphic_assets.dart';
import '../../core/widgets/responsive_page_frame.dart';
import '../../core/widgets/wow_motion.dart';
import '../../models/subject.dart';
import '../../core/theme/app_theme.dart';
import '../../data/curriculum.dart';
import '../lesson/lesson_screen.dart';

/// Экран предмета: горизонтальная карта уровней вместо вертикального списка.
/// Все темы доступны свайпом влево/вправо; экран полностью помещается
/// по высоте, прокрутки вверх‑вниз нет.
class SubjectScreen extends StatelessWidget {
  const SubjectScreen(
      {super.key, required this.subject, required this.schoolClass});

  final Subject subject;
  final int schoolClass;

  static const _palette = <Color>[
    Color(0xFF2E7CD6),
    Color(0xFFFF9F2E),
    Color(0xFF8B5CF6),
    Color(0xFF2FBF71),
    Color(0xFFEC5FA8),
    Color(0xFF29B6C8),
  ];

  void _openLesson(BuildContext context, String topic) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LessonScreen(
          subject: subject.title,
          topic: topic,
          schoolClass: schoolClass,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topics = topicsFor(subject.title, schoolClass);
    final artwork3d = subject.assetPath ?? subjectAssetPath(subject.title);

    return SkyBackground(
        child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: FitTitle(
          subject.title,
          fontSize: 21,
          color: AppTheme.navy,
          textAlign: TextAlign.left,
        ),
      ),
      body: ResponsivePageFrame(
        maxWidth: 980,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            children: [
              GameHeader(
                title: subject.title,
                subtitle:
                    '$schoolClass класс • ${topics.length} тем • объяснение и игры',
                color: subject.color,
                asset: artwork3d,
                icon: subject.icon,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: FitTitle(
                      'Темы для изучения',
                      fontSize: 22,
                      color: AppTheme.navy,
                      textAlign: TextAlign.left,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppTheme.sky,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      '${topics.length} тем',
                      style: const TextStyle(
                          color: AppTheme.navy, fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: topics.isEmpty
                    ? const GameTile(
                        color: Color(0xFFEAF4FF),
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.menu_book_rounded,
                                  size: 58, color: AppTheme.blue),
                              SizedBox(height: 14),
                              Text(
                                'Учебный план этого предмета готовится',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.navy),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Материалы будут добавляться по классам и проверяться на соответствие школьной программе.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: AppTheme.muted, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      )
                    : GameCarousel(
                        key: ValueKey(
                            'subject-topics-${subject.title}-$schoolClass'),
                        children: [
                          for (var i = 0; i < topics.length; i++)
                            CarouselLevelCard(
                              title: topics[i],
                              subtitle: 'Объяснение • пример • упражнения',
                              color: _palette[i % _palette.length],
                              asset: artwork3d,
                              icon: subject.icon,
                              stars: i == 0 ? 3 : (i % 3) + 1,
                              badge: 'УРОВЕНЬ ${i + 1}',
                              onPlay: () => _openLesson(context, topics[i]),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Листай карту уровней влево и вправо',
                style: TextStyle(
                    color: AppTheme.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}
