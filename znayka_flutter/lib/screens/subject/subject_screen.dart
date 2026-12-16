import 'package:flutter/material.dart';
import '../../core/widgets/responsive_page_frame.dart';
import '../../models/subject.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clay_card.dart';
import '../../data/curriculum.dart';
import '../../core/widgets/graphic_assets.dart';
import '../lesson/lesson_screen.dart';

class SubjectScreen extends StatelessWidget {
  const SubjectScreen(
      {super.key, required this.subject, required this.schoolClass});

  final Subject subject;
  final int schoolClass;

  @override
  Widget build(BuildContext context) {
    final topics = topicsFor(subject.title, schoolClass);
    final artwork3d = subject.assetPath ?? subjectAssetPath(subject.title);

    return Scaffold(
      appBar: AppBar(title: Text(subject.title)),
      body: ResponsivePageFrame(
        maxWidth: 980,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            ClayCard(
              color: subject.color,
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('ШКОЛЬНЫЙ ПРЕДМЕТ',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.1)),
                        const SizedBox(height: 7),
                        Text(subject.title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                height: 1.1,
                                fontWeight: FontWeight.w900)),
                        const SizedBox(height: 7),
                        Text('$schoolClass класс • учебная программа',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (artwork3d != null)
                    GraphicImage(artwork3d,
                        width: 104,
                        height: 104,
                        fit: BoxFit.contain,
                        fallbackIcon: subject.icon,
                        fallbackColor: Colors.white)
                  else
                    Icon(subject.icon, color: Colors.white, size: 66),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(children: [
              const Expanded(
                  child: Text('Темы для изучения',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.navy))),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                    color: AppTheme.sky,
                    borderRadius: BorderRadius.circular(14)),
                child: Text('${topics.length} тем',
                    style: const TextStyle(
                        color: AppTheme.navy, fontWeight: FontWeight.w900)),
              ),
            ]),
            const SizedBox(height: 8),
            if (topics.isEmpty)
              const ClayCard(
                color: Color(0xFFF2F7FC),
                child: Column(children: [
                  Icon(Icons.menu_book_rounded, size: 42, color: AppTheme.blue),
                  SizedBox(height: 10),
                  Text('Учебный план этого предмета готовится',
                      style: TextStyle(
                          fontWeight: FontWeight.w900, color: AppTheme.navy),
                      textAlign: TextAlign.center),
                  SizedBox(height: 6),
                  Text(
                      'Материалы будут добавляться по классам и проверяться на соответствие школьной программе. Пока здесь нет непроверенных шаблонных уроков.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.muted)),
                ]),
              )
            else
              for (var index = 0; index < topics.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: ClayCard(
                    color: Color.lerp(subject.color, Colors.white, 0.10)!,
                    padding: const EdgeInsets.all(14),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LessonScreen(
                          subject: subject.title,
                          topic: topics[index],
                          schoolClass: schoolClass,
                        ),
                      ),
                    ),
                    child: Row(children: [
                      CircleAvatar(
                        backgroundColor:
                            Color.lerp(subject.color, Colors.white, .82),
                        child: Text('${index + 1}',
                            style: TextStyle(
                                color: subject.color,
                                fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(topics[index],
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 15)),
                            const SizedBox(height: 2),
                            Text('Объяснение • пример • упражнения',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.muted,
                                    fontWeight: FontWeight.w600)),
                          ])),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          size: 16, color: AppTheme.muted),
                    ]),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
