import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/widgets/game_sx.dart';
import '../../core/widgets/graphic_assets.dart';
import '../../core/widgets/responsive_page_frame.dart';
import '../../core/widgets/wow_motion.dart';
import '../../data/lesson_materials.dart';
import '../quiz/quiz_screen.dart';
import 'food_chain_practice.dart';

/// Урок без вертикальной прокрутки: три крупные игровые страницы.
/// Текст переносится внутри доступной высоты; на очень низких экранах
/// шрифт аккуратно уменьшается через [LayoutBuilder].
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
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final material =
        lessonMaterialFor(widget.subject, widget.topic, widget.schoolClass);
    return SkyBackground(
        child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: FitTitle(
          widget.topic,
          fontSize: 20,
          color: AppTheme.navy,
          textAlign: TextAlign.left,
        ),
      ),
      body: ResponsivePageFrame(
        maxWidth: 860,
        child: material == null ? _materialPending() : _lessonBody(material),
      ),
    ));
  }

  Widget _lessonBody(LessonMaterial material) {
    final isFoodChain = widget.subject == 'Биология' &&
        widget.topic.toLowerCase().contains('пищевые цепи');
    final pages = <Widget>[
      _introCard(material),
      _textCard(
        title: 'Правило',
        icon: Icons.lightbulb_rounded,
        text: material.rule,
        color: const Color(0xFFFFB52E),
        footer: material.practiceHint,
      ),
      _textCard(
        title: 'Пример',
        icon: Icons.auto_stories_rounded,
        text: material.example,
        color: const Color(0xFF8B5CF6),
        footer: material.practiceHint,
      ),
      if (isFoodChain) const FoodChainPractice(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 620;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, compact ? 8 : 12, 16, 14),
          child: Column(
            children: [
              Expanded(
                child: GameCarousel(
                  key: ValueKey('lesson-carousel-$_page'),
                  initialPage: _page,
                  onPageChanged: (page) {
                    if (_page != page) setState(() => _page = page);
                  },
                  children: pages,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ClayButton(
                    color: AppTheme.sky,
                    foregroundColor: AppTheme.navy,
                    borderRadius: 18,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    minSize: const Size(48, 48),
                    onPressed: () => VoiceManager.instance.speak(
                        '${material.introduction} Правило. ${material.rule} Пример. ${material.example}',
                        character: VoiceCharacter.owl),
                    child: const Icon(Icons.volume_up_rounded, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: compact ? 50 : 56,
                      child: GameTile(
                        key: const ValueKey('lesson-open-exercises'),
                        color: const Color(0xFFFF9F2E),
                        borderRadius: 20,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuizScreen(
                              subject: widget.subject,
                              topic: widget.topic,
                              schoolClass: widget.schoolClass,
                            ),
                          ),
                        ),
                        child: const Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.play_arrow_rounded,
                                  color: Colors.white, size: 26),
                              SizedBox(width: 8),
                              Flexible(
                                child: FitTitle(
                                  'ИГРАТЬ',
                                  fontSize: 19,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Перейти к упражнениям',
                style: TextStyle(
                    color: AppTheme.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _introCard(LessonMaterial material) {
    return GameTile(
      color: const Color(0xFF2E7CD6),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_rounded,
                  color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: FitTitle(
                  '${widget.subject} • ${widget.schoolClass} класс',
                  fontSize: 15,
                  textAlign: TextAlign.left,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 560,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.topic,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        height: 1.12,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Fredoka',
                        fontFamilyFallback: AppTheme.displayFallback,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      material.introduction,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.42,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GameStars(filled: 3, fontSize: 24),
            ],
          ),
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.center,
            child: GraphicImage(
              'assets/pixar_fresh/subj_math.png',
              width: 76,
              height: 76,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.all(Radius.circular(22)),
              fallbackIcon: Icons.face_rounded,
              fallbackColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _textCard({
    required String title,
    required IconData icon,
    required String text,
    required Color color,
    required String footer,
  }) {
    return GameTile(
      color: color,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 27),
              const SizedBox(width: 10),
              Expanded(
                child: FitTitle(title,
                    fontSize: 27, textAlign: TextAlign.left, maxLines: 1),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 560,
                child: Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    height: 1.42,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            footer,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: .9),
              fontSize: 12,
              height: 1.3,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _materialPending() => Padding(
        padding: const EdgeInsets.all(20),
        child: GameTile(
          color: const Color(0xFFEAF4FF),
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.menu_book_rounded,
                    size: 58, color: AppTheme.blue),
                const SizedBox(height: 16),
                Text(
                  widget.topic,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.navy),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Полный урок для этой темы ещё готовится. Здесь появятся объяснение, правило, разобранные примеры и упражнения.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.muted, height: 1.45),
                ),
              ],
            ),
          ),
        ),
      );
}
