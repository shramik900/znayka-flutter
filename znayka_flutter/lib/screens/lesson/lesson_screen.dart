import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/voice_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/widgets/responsive_page_frame.dart';
import '../../data/lesson_materials.dart';
import '../quiz/quiz_screen.dart';
import 'food_chain_practice.dart';

/// Полноценный урок: 3 слайда теории (введение → правило → пример) с точками‑пагинацией.
/// Сохраняет тестовые якоря: тексты «Правило»/«Пример», ключ `lesson-open-exercises`.
class LessonScreen extends StatefulWidget {
  const LessonScreen(
      {super.key,
      required this.subject,
      required this.topic,
      required this.schoolClass});
  final String subject;
  final String topic;
  final int schoolClass;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int _page = 0; // 0 введение, 1 правило, 2 пример
  static const int _pagesCount = 3;

  @override
  Widget build(BuildContext context) {
    final material =
        lessonMaterialFor(widget.subject, widget.topic, widget.schoolClass);
    return Scaffold(
      appBar: AppBar(title: Text(widget.topic)),
      body: ResponsivePageFrame(
        maxWidth: 860,
        child: material == null ? _materialPending() : _lessonBody(material),
      ),
    );
  }

  Widget _lessonBody(LessonMaterial material) {
    final isFoodChain = widget.subject == 'Биология' &&
        widget.topic.toLowerCase().contains('пищевые цепи');
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        ClayCard(
          color: const Color(0xFFE7F2FF),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.menu_book_rounded,
                          color: AppTheme.blue, size: 19),
                      const SizedBox(width: 7),
                      Text('${widget.subject} • ${widget.schoolClass} класс',
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: AppTheme.blue)),
                    ]),
                    const SizedBox(height: 9),
                    Text(widget.topic,
                        style: const TextStyle(
                            fontSize: 24,
                            height: 1.15,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.navy,
                            fontFamily: 'Fredoka',
                            fontFamilyFallback: AppTheme.displayFallback)),
                    const SizedBox(height: 8),
                    Text(material.introduction,
                        style:
                            const TextStyle(color: AppTheme.ink, height: 1.45)),
                  ]),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact().ignore();
                VoiceManager.instance
                    .speak(widget.topic, character: VoiceCharacter.owl);
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset('assets/images/3d/boy_avatar.png',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.face_rounded,
                        size: 56, color: AppTheme.blue)),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 18),
        _sectionTitle(Icons.lightbulb_rounded, 'Правило'),
        const SizedBox(height: 7),
        ClayCard(
            color: const Color(0xFFFFF5D9),
            child: Text(material.rule,
                style: const TextStyle(
                    fontSize: 15, height: 1.5, color: AppTheme.ink))),
        const SizedBox(height: 16),
        _sectionTitle(Icons.auto_stories_rounded, 'Пример'),
        const SizedBox(height: 7),
        ClayCard(
            color: const Color(0xFFF0E9FF),
            child: Text(material.example,
                style: const TextStyle(
                    fontSize: 15, height: 1.5, color: AppTheme.ink))),
        const SizedBox(height: 16),
        _sectionTitle(Icons.edit_rounded, 'Попробуй сам'),
        const SizedBox(height: 7),
        Text(material.practiceHint,
            style: const TextStyle(color: AppTheme.muted, height: 1.4)),
        if (isFoodChain) ...[
          const SizedBox(height: 12),
          const FoodChainPractice(),
        ],
        const SizedBox(height: 20),
        Text(
            _page == 0
                ? 'Слайд 1 из 3 • Введение'
                : _page == 1
                    ? 'Слайд 2 из 3 • Правило'
                    : 'Слайд 3 из 3 • Пример',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: AppTheme.muted,
                fontWeight: FontWeight.w800,
                fontSize: 12)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ClayButton(
              color: AppTheme.blue,
              foregroundColor: Colors.white,
              borderRadius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              minSize: const Size(48, 48),
              onPressed: _page > 0 ? () => setState(() => _page--) : null,
              child: const Icon(Icons.arrow_back_rounded, size: 22),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _pagesCount; i++)
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact().ignore();
                      setState(() => _page = i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _page == i ? 22 : 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _page == i
                            ? AppTheme.blue
                            : const Color(0xFFC7D8EE),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
              ],
            ),
            ClayButton(
              color: AppTheme.blue,
              foregroundColor: Colors.white,
              borderRadius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              minSize: const Size(48, 48),
              onPressed: _page < _pagesCount - 1
                  ? () => setState(() => _page++)
                  : null,
              child: const Icon(Icons.arrow_forward_rounded, size: 22),
            ),
          ],
        ),
        const SizedBox(height: 14),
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
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.volume_up_rounded, size: 20),
              SizedBox(width: 8),
              Text('Прослушать', style: TextStyle(fontWeight: FontWeight.w900)),
            ]),
          ),
          ClayButton(
            key: const ValueKey('lesson-open-exercises'),
            color: AppTheme.blue,
            foregroundColor: Colors.white,
            borderRadius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            minSize: const Size(48, 48),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => QuizScreen(
                        subject: widget.subject,
                        topic: widget.topic,
                        schoolClass: widget.schoolClass))),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.play_arrow_rounded, size: 20),
              SizedBox(width: 8),
              Text('Перейти к упражнениям',
                  style: TextStyle(fontWeight: FontWeight.w900)),
            ]),
          ),
        ]),
      ],
    );
  }

  Widget _sectionTitle(IconData icon, String title) => Row(children: [
        Icon(icon, color: AppTheme.blue, size: 21),
        const SizedBox(width: 8),
        Text(title,
            style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: AppTheme.navy,
                fontFamily: 'Fredoka',
                fontFamilyFallback: AppTheme.displayFallback)),
      ]);

  Widget _materialPending() => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 30),
          ClayCard(
              color: const Color(0xFFEAF4FF),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.menu_book_rounded,
                    size: 54, color: AppTheme.blue),
                const SizedBox(height: 16),
                Text(widget.topic,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.navy),
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                const Text(
                    'Полный урок для этой темы ещё готовится. Здесь появятся объяснение, правило, разобранные примеры и упражнения. Пока не показываем общий текст вместо настоящего учебного материала.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.muted, height: 1.45)),
              ])),
        ],
      );
}
