import 'package:flutter/material.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/models/subject_model.dart';
import 'package:znayka/screens/quiz_screen.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/game_app_bar.dart';
import 'package:znayka/widgets/toy_3d_button.dart';
import 'package:znayka/widgets/toy_3d_card.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';

class LessonScreen extends StatefulWidget {
  final Subject subject;
  final Lesson lesson;
  final int gradeGroup;

  const LessonScreen({
    super.key,
    required this.subject,
    required this.lesson,
    this.gradeGroup = 0,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int _selectedExample = 2;
  int _selectedTopic = 0;
  static const _examples = [
    ['1', '2'],
    ['2', '3'],
    ['3', '4'],
  ];

  bool get _isMath => widget.subject.id == 'math';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GameAppBar(
        title: 'Урок: ${widget.subject.name}',
        showBack: true,
        onBack: () => Navigator.pop(context),
      ),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, c) {
              final isLandscape = c.maxWidth > c.maxHeight;
              if (isLandscape) {
                return Row(
                  children: [
                    Expanded(flex: 6, child: _buildLessonCard(context)),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/boy_graduate.png',
                            width: 150,
                            height: 150,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 20),
                          Toy3DCard(
                            color: Colors.white.withValues(alpha: 0.9),
                            child: const Padding(
                              padding: EdgeInsets.all(12),
                              child: Text(
                                'Я помогу тебе!',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.textDark,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return _buildLessonCard(context);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLessonCard(BuildContext context) {
    return _isMath ? _buildMathCard(context) : _buildTheoryCard(context);
  }

  Widget _gradeBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        gradient: AppTheme.gradientForColor(widget.subject.color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          SubjectsData.gradeLabel(widget.gradeGroup),
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _titleRow() {
    return Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              'Тема: ${widget.lesson.title}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        _gradeBadge(),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Математика: дроби 3/4, пицца и примеры 1/2, 2/3, 3/4.
  // ---------------------------------------------------------------------------
  Widget _buildMathCard(BuildContext context) {
    final num = _examples[_selectedExample][0];
    final den = _examples[_selectedExample][1];
    return Toy3DCard(
      padding: const EdgeInsets.all(16),
      radius: 24,
      color: Colors.white.withValues(alpha: 0.95),
      child: Column(
        children: [
          _titleRow(),
          const SizedBox(height: 4),
          Text(
            widget.lesson.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMuted,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Toy3DCard(
                      color: AppTheme.accentBlue,
                      radius: 20,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Column(
                          key: ValueKey('$num/$den'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              num,
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.0,
                              ),
                            ),
                            Container(
                              width: 56,
                              height: 4,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            Text(
                              den,
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Center(
                    child: Toy3DCard(
                      color: Colors.white,
                      radius: 20,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/images/pizza_fraction.png',
                          width: 120,
                          height: 120,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'Примеры:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: List.generate(_examples.length, (i) {
                    final active = i == _selectedExample;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: i == _examples.length - 1 ? 0 : 6,
                        ),
                        child: Toy3DCard(
                          color: active ? AppTheme.accentOrange : Colors.white,
                          radius: 16,
                          onTap: () => setState(() => _selectedExample = i),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${_examples[i][0]}/${_examples[i][1]}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: active ? Colors.white : AppTheme.textDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: Toy3DButton(
              text: 'Перейти к заданию →',
              onPressed: _openQuiz,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Остальные 11 предметов: наглядная теория + большая иллюстрация предмета
  // и три переключаемые темы вместо дробей.
  // ---------------------------------------------------------------------------
  Widget _buildTheoryCard(BuildContext context) {
    final topics = SubjectsData.topicsFor(widget.subject.id);
    final topic = topics[_selectedTopic % topics.length];
    final compact = MediaQuery.sizeOf(context).height < 450;
    return Toy3DCard(
      padding: EdgeInsets.all(compact ? 12 : 16),
      radius: 24,
      color: Colors.white.withValues(alpha: 0.95),
      child: Column(
        children: [
          _titleRow(),
          const SizedBox(height: 4),
          Text(
            widget.lesson.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMuted,
              height: 1.18,
            ),
          ),
          SizedBox(height: compact ? 3 : 5),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: _TheoryVisualCard(
                    topic: topic,
                    subject: widget.subject,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 4,
                  child: _SubjectIllustration(subject: widget.subject),
                ),
              ],
            ),
          ),
          SizedBox(height: compact ? 3 : 5),
          Row(
            children: [
              const Text(
                'Темы:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Row(
                  children: List.generate(topics.length, (i) {
                    final active = i == _selectedTopic;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: i == topics.length - 1 ? 0 : 5,
                        ),
                        child: Toy3DCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 4,
                          ),
                          radius: 14,
                          gradient: active
                              ? AppTheme.orangeGradient
                              : const LinearGradient(
                                  colors: [Colors.white, Color(0xFFE6F4FF)],
                                ),
                          onTap: () => setState(() => _selectedTopic = i),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              topics[i].title,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: active ? Colors.white : AppTheme.textDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 4 : 6),
          SizedBox(
            height: compact ? 36 : 42,
            child: Toy3DButton(
              text: 'К заданию',
              onPressed: _openQuiz,
            ),
          ),
        ],
      ),
    );
  }

  void _openQuiz() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          subject: widget.subject,
          lesson: widget.lesson,
        ),
      ),
    );
  }
}

class _TheoryVisualCard extends StatelessWidget {
  final LessonTopicInfo topic;
  final Subject subject;

  const _TheoryVisualCard({required this.topic, required this.subject});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFEAF6FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFBFE3FF), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: subject.color.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(6),
      child: LayoutBuilder(
        builder: (context, c) {
          return Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: (c.maxWidth - 6).clamp(96.0, 300.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(topic.icon, size: 16, color: subject.color),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            topic.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppTheme.gradientForColor(subject.color),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.8),
                          width: 1.4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: subject.color.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          topic.highlight,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: Color(0x66000000),
                                blurRadius: 3,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      topic.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMuted,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SubjectIllustration extends StatelessWidget {
  final Subject subject;

  const _SubjectIllustration({required this.subject});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.gradientForColor(subject.color),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: subject.color.withValues(alpha: 0.32),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(6),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(subject.icon, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
