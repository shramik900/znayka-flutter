import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/widgets/responsive_page_frame.dart';
import '../../data/lesson_materials.dart';
import '../quiz/quiz_screen.dart';
import 'food_chain_practice.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.subject, required this.topic, required this.schoolClass});
  final String subject;
  final String topic;
  final int schoolClass;

  @override
  Widget build(BuildContext context) {
    final material = lessonMaterialFor(subject, topic, schoolClass);
    return Scaffold(
      appBar: AppBar(title: Text(topic)),
      body: ResponsivePageFrame(maxWidth: 860, child: material == null ? _materialPending() : ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          ClayCard(
            color: const Color(0xFFE7F2FF),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.menu_book_rounded, color: AppTheme.blue, size: 19),
                const SizedBox(width: 7),
                Text('$subject • $schoolClass класс',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.blue)),
              ]),
              const SizedBox(height: 9),
              Text(topic, style: const TextStyle(fontSize: 24, height: 1.15,
                fontWeight: FontWeight.w900, color: AppTheme.navy,
                fontFamily: 'Fredoka', fontFamilyFallback: AppTheme.displayFallback)),
              const SizedBox(height: 8),
              Text(material.introduction, style: const TextStyle(color: AppTheme.ink, height: 1.45)),
            ]),
          ),
          const SizedBox(height: 18),
          _sectionTitle(Icons.lightbulb_rounded, 'Правило'),
          const SizedBox(height: 7),
          ClayCard(color: const Color(0xFFFFF5D9),
            child: Text(material.rule, style: const TextStyle(fontSize: 15, height: 1.5, color: AppTheme.ink))),
          const SizedBox(height: 16),
          _sectionTitle(Icons.auto_stories_rounded, 'Пример'),
          const SizedBox(height: 7),
          ClayCard(color: const Color(0xFFF0E9FF),
            child: Text(material.example, style: const TextStyle(fontSize: 15, height: 1.5, color: AppTheme.ink))),
          const SizedBox(height: 16),
          _sectionTitle(Icons.edit_rounded, 'Попробуй сам'),
          const SizedBox(height: 7),
          Text(material.practiceHint, style: const TextStyle(color: AppTheme.muted, height: 1.4)),
          if (subject == 'Биология' && topic.toLowerCase().contains('пищевые цепи')) ...[
            const SizedBox(height: 12), const FoodChainPractice(),
          ],
          const SizedBox(height: 20),
          Wrap(spacing: 9, runSpacing: 9, children: [
            ClayButton(
              color: AppTheme.sky,
              foregroundColor: AppTheme.navy,
              borderRadius: 18,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              minSize: const Size(48, 48),
              onPressed: () => VoiceManager.instance.speak(
                '${material.introduction} Правило. ${material.rule} Пример. ${material.example}',
                character: VoiceCharacter.owl),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.volume_up_rounded, size: 20),
                const SizedBox(width: 8),
                const Text('Прослушать', style: TextStyle(fontWeight: FontWeight.w900)),
              ]),
            ),
            ClayButton(
              key: const ValueKey('lesson-open-exercises'),
              color: AppTheme.blue,
              foregroundColor: Colors.white,
              borderRadius: 18,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              minSize: const Size(48, 48),
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => QuizScreen(subject: subject, topic: topic, schoolClass: schoolClass))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.play_arrow_rounded, size: 20),
                const SizedBox(width: 8),
                const Text('Перейти к упражнениям', style: TextStyle(fontWeight: FontWeight.w900)),
              ]),
            ),
          ]),
        ],
      )),
    );
  }

  Widget _sectionTitle(IconData icon, String title) => Row(children: [
    Icon(icon, color: AppTheme.blue, size: 21), const SizedBox(width: 8),
    Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppTheme.navy,
      fontFamily: 'Fredoka', fontFamilyFallback: AppTheme.displayFallback)),
  ]);

  Widget _materialPending() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const SizedBox(height: 30),
      ClayCard(color: const Color(0xFFEAF4FF), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.menu_book_rounded, size: 54, color: AppTheme.blue),
        const SizedBox(height: 16),
        Text(topic, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.navy),
          textAlign: TextAlign.center),
        const SizedBox(height: 12),
        const Text('Полный урок для этой темы ещё готовится. Здесь появятся объяснение, правило, разобранные примеры и упражнения. Пока не показываем общий текст вместо настоящего учебного материала.',
          textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, height: 1.45)),
      ])),
    ],
  );
}
