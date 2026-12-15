import 'package:flutter/material.dart';
import '../../core/widgets/responsive_page_frame.dart';
import '../../models/subject.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clay_card.dart';
import '../../data/curriculum.dart';
import '../lesson/lesson_screen.dart';

const Map<String, String> _subject3dArtwork = {
  'Математика': 'assets/images/3d/subj_math.png',
  'Геометрия': 'assets/images/3d/subj_geometry.png',
  'Русский язык': 'assets/images/3d/subj_russian.png',
  'Литературное чтение': 'assets/images/3d/subj_reading.png',
  'Литература': 'assets/images/3d/subj_literature.png',
  'Татарский язык': 'assets/images/3d/subj_tatar_lang.png',
  'Татарская литература': 'assets/images/3d/subj_tatar_lit.png',
  'История': 'assets/images/3d/subj_history.png',
  'География': 'assets/images/3d/subj_geography.png',
  'Биология': 'assets/images/3d/subj_biology.png',
  'Физика': 'assets/images/3d/subj_physics.png',
  'Информатика': 'assets/images/3d/subj_informatics.png',
  'Химия': 'assets/images/3d/subj_chemistry.png',
  'Окружающий мир': 'assets/images/3d/subj_nature.png',
  'Труд (технология)': 'assets/images/3d/subj_tech.png',
  'Обществознание': 'assets/images/3d/subj_society.png',
  'Иностранный язык': 'assets/images/3d/subj_foreign.png',
  'Музыка': 'assets/images/3d/subj_music.png',
  'Изобразительное искусство': 'assets/images/3d/subj_art.png',
  'Физическая культура': 'assets/images/3d/subj_pe.png',
};

const Map<String, String> _subjectArtwork = {
  'Математика': '26ea0ba3e3c292db775cfb59f53a65d6adf80990.png',
  'Геометрия': '26ea0ba3e3c292db775cfb59f53a65d6adf80990.png',
  'Русский язык': '46c07f9032845d7e0a96da2e7b6565066459eca0.png',
  'Литературное чтение': 'e205c10634b5c4b4e0ddc9f411290cbd551edd21.png',
  'Литература': '7fbc50d4a96e6e9d1632905ed24de77b06f4c56d.png',
  'Татарский язык': '4507fa495ba66eb2a9cc5d754692254259b8622e.png',
  'Татарская литература': 'e205c10634b5c4b4e0ddc9f411290cbd551edd21.png',
  'История': '9a2cbf6efb06ad19047562c2e8c6c883733ae530.png',
  'География': 'eeedb6d08f0731fa8e3297ab24fd1b2397833b16.png',
  'Биология': '15465201af62597d21e619521111ab27b00d0dfe.png',
  'Физика': '37fec71ad6343286899b7e25d1e39d2de0e69c4c.png',
  'Информатика': '40f87411d1af646584f066c46eac2667a79cf9b0.png',
  'Химия': 'fa58b801baa971501f34de1fb27dcff37574a5f0.png',
  'Окружающий мир': '6cf29dea27352b193a3fdb79a08aef1d64f43c69.png',
  'Труд (технология)': '147365ea40a8f4a56ac728d6ce2c0028ba64a61e.png',
};

class SubjectScreen extends StatelessWidget {
  const SubjectScreen({super.key, required this.subject, required this.schoolClass});

  final Subject subject;
  final int schoolClass;

  @override
  Widget build(BuildContext context) {
    final topics = topicsFor(subject.title, schoolClass);
    final artwork = _subjectArtwork[subject.title];
    final artwork3d = _subject3dArtwork[subject.title];

    return Scaffold(
      appBar: AppBar(title: Text(subject.title)),
      body: ResponsivePageFrame(maxWidth: 980, child: ListView(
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
                        style: TextStyle(color: Colors.white70, fontSize: 10,
                          fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                      const SizedBox(height: 7),
                      Text(subject.title,
                        style: const TextStyle(color: Colors.white, fontSize: 23,
                          height: 1.1, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 7),
                      Text('$schoolClass класс • учебная программа',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (artwork3d != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(artwork3d,
                      width: 104, height: 104, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => artwork != null
                        ? Image.asset('assets/images/figma/$artwork',
                            width: 104, height: 104, fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Icon(subject.icon, color: Colors.white, size: 66))
                        : Icon(subject.icon, color: Colors.white, size: 66)),
                  )
                else if (artwork != null)
                  Image.asset('assets/images/figma/$artwork',
                    width: 104, height: 104, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(subject.icon, color: Colors.white, size: 66))
                else
                  Icon(subject.icon, color: Colors.white, size: 66),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(children: [
            const Expanded(child: Text('Темы для изучения',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.navy))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(color: AppTheme.sky, borderRadius: BorderRadius.circular(14)),
              child: Text('${topics.length} тем',
                style: const TextStyle(color: AppTheme.navy, fontWeight: FontWeight.w900)),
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
                  style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.navy),
                  textAlign: TextAlign.center),
                SizedBox(height: 6),
                Text('Материалы будут добавляться по классам и проверяться на соответствие школьной программе. Пока здесь нет непроверенных шаблонных уроков.',
                  textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted)),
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
                      backgroundColor: Color.lerp(subject.color, Colors.white, .82),
                      child: Text('${index + 1}',
                        style: TextStyle(color: subject.color, fontWeight: FontWeight.w900)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(topics[index], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text('Объяснение • пример • упражнения', style: const TextStyle(fontSize: 12, color: AppTheme.muted, fontWeight: FontWeight.w600)),
                    ])),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.muted),
                  ]),
                ),
              ),
        ],
      ),),
    );
  }
}
