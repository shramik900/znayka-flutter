import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/widgets/game_sx.dart';
import '../../core/widgets/graphic_assets.dart';
import '../../core/widgets/wow_motion.dart';
import '../../data/generated_practice.dart';

class _Question {
  const _Question({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class _DraftStroke {
  _DraftStroke({required this.eraser, List<Offset?>? points})
      : points = points ?? <Offset?>[];

  final bool eraser;
  final List<Offset?> points;
}

class QuizScreen extends StatefulWidget {
  const QuizScreen(
      {super.key,
      required this.subject,
      required this.topic,
      required this.schoolClass});

  final String subject;
  final String topic;
  final int schoolClass;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _answer = -1;
  int _attemptsLeft = 3;
  int _starsEarned = 0;
  bool _celebrating = false;
  bool _checked = false;
  bool _savedResult = false;
  List<_DraftStroke> _draftStrokes = <_DraftStroke>[];

  _Question? get _question {
    final generated = generatedPracticeQuestionFor(
      widget.subject,
      widget.topic,
      widget.schoolClass,
    );
    if (generated != null) {
      return _Question(
        prompt: generated.prompt,
        options: generated.options,
        correctIndex: generated.correctIndex,
        explanation: generated.explanation,
      );
    }
    return _questionFor(widget.subject, widget.topic, widget.schoolClass);
  }

  @override
  Widget build(BuildContext context) {
    final question = _question;

    return SkyBackground(
        child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Проверка знаний'),
        actions: [
          IconButton(
            tooltip: 'В избранное',
            onPressed: () async {
              await SaveManager.instance
                  .toggleFavorite('${widget.subject}: ${widget.topic}');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Урок сохранён в «Избранное»')));
              }
            },
            icon: const Icon(Icons.favorite_border_rounded),
          ),
          IconButton(
            tooltip: 'Черновик',
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => _DraftSheet(
                initialStrokes: _draftStrokes,
                onChanged: (strokes) => setState(() => _draftStrokes = strokes),
              ),
            ),
            icon: const Icon(Icons.edit_note),
          ),
        ],
      ),
      body: question == null ? _notReady() : _buildQuestion(question),
    ));
  }

  Widget _notReady() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.menu_book_rounded,
                  size: 56, color: Colors.blueGrey),
              const SizedBox(height: 16),
              Text(
                widget.topic,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Для этой темы проверочное задание ещё готовится. '
                'Я не буду подменять его вопросом по другому предмету.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ClayButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Вернуться к теме'),
              ),
            ],
          ),
        ),
      );

  Widget _buildQuestion(_Question question) {
    const answerColors = [
      Color(0xFF1689F5),
      Color(0xFF20B86A),
      Color(0xFFFF8A24),
      Color(0xFF7C4AE0),
    ];
    final answerIcons = [
      Icons.star_rounded,
      Icons.emoji_events_rounded,
      Icons.auto_awesome_rounded,
      Icons.favorite_rounded,
    ];
    final isCorrect = _checked && _answer == question.correctIndex;
    final progress = _checked
        ? (isCorrect ? 1.0 : _attemptsLeft / 3)
        : 1 - _attemptsLeft / 3;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                key: const ValueKey('quiz-progress'),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .88),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x26335D91),
                        blurRadius: 12,
                        offset: Offset(0, 5)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: FitTitle(
                            widget.subject,
                            fontSize: 16,
                            color: const Color(0xFF173B70),
                            textAlign: TextAlign.left,
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('Задание 1 из 1',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF51708F))),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          Text(
                            i < _attemptsLeft ? '❤️' : '🤍',
                            key: ValueKey('quiz-heart-$i'),
                            style: const TextStyle(fontSize: 22),
                          ),
                        ],
                        const SizedBox(width: 12),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress.clamp(0, 1),
                              minHeight: 14,
                              backgroundColor: const Color(0xFFDCEBFF),
                              valueColor: const AlwaysStoppedAnimation(
                                  Color(0xFF20B86A)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GameStars(
                            filled: isCorrect ? 3 : _starsEarned, fontSize: 22),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: ClayCard(
                      padding: EdgeInsets.zero,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: 640,
                          height: 340,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAF4FF),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                        color: const Color(0xFFBFDCFF)),
                                  ),
                                  child: FitTitle(
                                    widget.topic,
                                    fontSize: 15,
                                    color: const Color(0xFF173B70),
                                    maxLines: 1,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  question.prompt,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF173B70),
                                    fontSize: 24,
                                    height: 1.28,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Fredoka',
                                    fontFamilyFallback:
                                        AppTheme.displayFallback,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: 64,
                                  height: 64,
                                  child: GameTile(
                                    color: const Color(0xFFFFB52E),
                                    borderRadius: 26,
                                    padding: EdgeInsets.zero,
                                    onTap: () {
                                      HapticFeedback.lightImpact().ignore();
                                      VoiceManager.instance.speak(
                                        question.prompt,
                                        character: VoiceCharacter.owl,
                                      );
                                    },
                                    child: const Center(
                                      child: Text('🔊',
                                          key: ValueKey('quiz-voice-button'),
                                          style: TextStyle(fontSize: 36)),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Послушай вопрос',
                                  style: TextStyle(
                                      color: Color(0xFF667C9C),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800),
                                ),
                                if (_checked) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: isCorrect
                                          ? const Color(0xFFE7F7EC)
                                          : const Color(0xFFFFF0E8),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                          color: isCorrect
                                              ? const Color(0xFF20B86A)
                                              : const Color(0xFFFF8A24)),
                                    ),
                                    child: Text(
                                      isCorrect
                                          ? 'Верно! Отличная работа! Ты получил +1 ⭐'
                                          : 'Пока неверно. $question.explanation',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: Color(0xFF173B70),
                                          fontSize: 15,
                                          height: 1.35,
                                          fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < question.options.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                SizedBox(
                  height: 60,
                  child: ClayButton(
                    key: ValueKey('quiz-answer-$i'),
                    color: _checked && i == question.correctIndex
                        ? const Color(0xFF20B86A)
                        : _checked && i == _answer
                            ? const Color(0xFFE95B68)
                            : answerColors[i % answerColors.length],
                    foregroundColor: Colors.white,
                    borderRadius: 20,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    minSize: const Size(48, 60),
                    onPressed: _checked
                        ? null
                        : () async {
                            setState(() => _answer = i);
                            if (i == question.correctIndex) {
                              await _celebrateCorrect(question);
                            } else {
                              setState(() {
                                _checked = true;
                                _attemptsLeft = (_attemptsLeft - 1).clamp(0, 3);
                              });
                              if (!_savedResult) {
                                await SaveManager.instance.addMistake(
                                  '${widget.subject}: ${widget.topic} — ${question.prompt}',
                                );
                                _savedResult = true;
                              }
                              if (mounted) {
                                await VoiceManager.instance.speak(
                                  'Ничего страшного, давай разберём решение.',
                                  character: VoiceCharacter.owl,
                                );
                              }
                            }
                          },
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .24),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            _checked && i == question.correctIndex
                                ? Icons.check_rounded
                                : _checked && i == _answer
                                    ? Icons.close_rounded
                                    : answerIcons[i % answerIcons.length],
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              question.options[i],
                              maxLines: 2,
                              style: const TextStyle(
                                  fontSize: 18,
                                  height: 1.15,
                                  fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (_checked && !isCorrect) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 56,
                  child: ClayButton(
                    color: AppTheme.successGreen,
                    foregroundColor: Colors.white,
                    borderRadius: 18,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    minSize: const Size(48, 56),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Завершить',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_celebrating && isCorrect) const _VictoryCelebration(),
        if (_celebrating && isCorrect)
          Positioned.fill(
            child: Center(
              child: Container(
                key: const ValueKey('quiz-victory-screen'),
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .97),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x55335D91),
                        blurRadius: 28,
                        offset: Offset(0, 14)),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GraphicImage(
                      'assets/pixar_fresh/subj_math.png',
                      width: 112,
                      height: 112,
                      fallbackIcon: Icons.emoji_events_rounded,
                      fallbackColor: Color(0xFFB97828),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Победа!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Color(0xFF173B70),
                          fontSize: 32,
                          fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Правильно! Ты получил +1 ⭐',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Color(0xFF51708F),
                          fontSize: 16,
                          height: 1.3,
                          fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ClayButton(
                        color: const Color(0xFFFF9F2E),
                        foregroundColor: Colors.white,
                        borderRadius: 18,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        minSize: const Size(48, 56),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Завершить',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _celebrateCorrect(_Question question) async {
    setState(() {
      _checked = true;
      _celebrating = true;
      _starsEarned = 3;
    });
    HapticFeedback.heavyImpact().ignore();
    if (mounted) setState(() {});
    if (!_savedResult) {
      await SaveManager.instance.addStars(1);
      _savedResult = true;
    }
    if (mounted) {
      await VoiceManager.instance.speak(
        'Правильно! Отличная работа! Ты получил одну звезду!',
        character: VoiceCharacter.owl,
      );
    }
    if (mounted) setState(() {});
  }

  _Question? _questionFor(String subject, String topic, int grade) {
    final normalized = topic.toLowerCase();

    if (subject == 'Математика') {
      if (normalized.contains('сложение и вычитание')) {
        if (grade == 1) {
          return const _Question(
            prompt: 'Сколько будет 4 + 3?',
            options: ['6', '7', '8', '9'],
            correctIndex: 1,
            explanation:
                'Если к четырём прибавить три, получится семь: 4 + 3 = 7.',
          );
        }
        if (grade == 2) {
          return const _Question(
            prompt: 'Сколько будет 28 + 14?',
            options: ['32', '40', '42', '44'],
            correctIndex: 2,
            explanation: '28 + 14 = 28 + 10 + 4 = 42.',
          );
        }
        return const _Question(
          prompt: 'Сколько будет 8 + 5?',
          options: ['12', '13', '14', '15'],
          correctIndex: 1,
          explanation: 'К восьми прибавляем пять: 8 + 5 = 13.',
        );
      }
      if (normalized.contains('умножение') || normalized.contains('деление')) {
        return const _Question(
          prompt: 'Сколько будет 6 × 7?',
          options: ['36', '40', '42', '48'],
          correctIndex: 2,
          explanation: 'Шесть групп по семь: 6 × 7 = 42.',
        );
      }
      if (normalized.contains('дол') || normalized.contains('дроб')) {
        return const _Question(
          prompt: 'Сколько будет 1/4 + 1/4?',
          options: ['1/4', '1/2', '3/4', '1'],
          correctIndex: 1,
          explanation:
              'Знаменатель одинаковый: складываем числители. 1/4 + 1/4 = 2/4 = 1/2.',
        );
      }
      if (normalized.contains('квадратные уравнения')) {
        return const _Question(
          prompt: 'Какие корни уравнения x² = 25?',
          options: ['Только 5', 'Только −5', '−5 и 5', '0 и 5'],
          correctIndex: 2,
          explanation: 'И 5², и (−5)² равны 25, поэтому корни: −5 и 5.',
        );
      }
      if (normalized.contains('линейные уравнения')) {
        return const _Question(
          prompt: 'Найди x: x + 3 = 8.',
          options: ['3', '4', '5', '6'],
          correctIndex: 2,
          explanation: 'Из обеих частей равенства вычитаем 3: x = 8 − 3 = 5.',
        );
      }
      if (normalized.contains('тригонометр')) {
        return const _Question(
          prompt: 'Чему равно sin 30°?',
          options: ['0', '1/2', '√2/2', '1'],
          correctIndex: 1,
          explanation:
              'Это одно из основных значений тригонометрических функций: sin 30° = 1/2.',
        );
      }
      if (normalized.contains('производн')) {
        return const _Question(
          prompt: 'Найди производную функции y = x².',
          options: ['x', '2x', 'x³', '2'],
          correctIndex: 1,
          explanation:
              'По правилу степени производная xⁿ равна n·xⁿ⁻¹, поэтому (x²)′ = 2x.',
        );
      }
    }

    if (subject == 'Русский язык') {
      if (normalized.contains('части речи') ||
          normalized.contains('существительное')) {
        return const _Question(
          prompt: 'Какое слово является именем существительным?',
          options: ['Бежать', 'Красивый', 'Книга', 'Быстро'],
          correctIndex: 2,
          explanation:
              'Существительное называет предмет и отвечает на вопросы «кто?» или «что?». Книга — что?',
        );
      }
      if (normalized.contains('состав слова') ||
          normalized.contains('морфем') ||
          normalized.contains('корень')) {
        return const _Question(
          prompt: 'В какой паре слова являются однокоренными?',
          options: [
            'Лесной и лесник',
            'Лес и лестница',
            'Вода и водитель',
            'Гора и гореть'
          ],
          correctIndex: 0,
          explanation:
              'Слова «лесной» и «лесник» имеют общий корень -лес- и связаны по смыслу.',
        );
      }
      if (normalized.contains('правописан') ||
          normalized.contains('орфограф')) {
        return const _Question(
          prompt: 'Выбери слово, написанное правильно.',
          options: ['Чюдо', 'Чудо', 'Чюда', 'Чюддо'],
          correctIndex: 1,
          explanation: 'В сочетании ЧУ пишется буква У: чудо.',
        );
      }
      if (normalized.contains('предложен') ||
          normalized.contains('синтаксис')) {
        return const _Question(
          prompt: 'Что обычно выражает законченную мысль?',
          options: ['Слог', 'Звук', 'Предложение', 'Буква'],
          correctIndex: 2,
          explanation: 'Предложение служит для выражения законченной мысли.',
        );
      }
    }
    if (subject == 'Биология') {
      if (normalized.contains('пищевые цепи')) {
        return const _Question(
          prompt: 'Какая пищевая цепь составлена правильно?',
          options: [
            'Сова → мышь → трава',
            'Трава → мышь → сова',
            'Волк → олень → трава',
            'Мышь → трава → сова',
          ],
          correctIndex: 1,
          explanation:
              'Мышь может питаться растительной пищей, а сова — охотиться на мышей. Стрелка показывает направление передачи вещества и энергии: от пищи к тому, кто её ест.',
        );
      }

      if (normalized.contains('клеточн')) {
        return const _Question(
          prompt:
              'Какая структура клетки хранит основную наследственную информацию у большинства эукариот?',
          options: ['Клеточная мембрана', 'Ядро', 'Цитоплазма', 'Вакуоль'],
          correctIndex: 1,
          explanation:
              'В ядре эукариотической клетки находятся хромосомы с основной частью наследственной информации.',
        );
      }
      if (normalized.contains('строение и функции органов растений')) {
        return const _Question(
          prompt:
              'Какой орган растения поглощает воду и минеральные вещества из почвы?',
          options: ['Цветок', 'Лист', 'Корень', 'Плод'],
          correctIndex: 2,
          explanation:
              'Корень закрепляет растение в почве и поглощает из неё воду с растворёнными минеральными веществами.',
        );
      }
    }

    if (subject == 'Физика') {
      if (normalized.contains('движение') ||
          normalized.contains('кинематика')) {
        return const _Question(
          prompt: 'Тело прошло 120 м за 20 с. Чему равна его средняя скорость?',
          options: ['4 м/с', '5 м/с', '6 м/с', '8 м/с'],
          correctIndex: 2,
          explanation: 'Средняя скорость v = s / t = 120 м / 20 с = 6 м/с.',
        );
      }
      if (normalized.contains('давление')) {
        return const _Question(
          prompt:
              'Как изменится давление при той же силе, если площадь опоры увеличить?',
          options: [
            'Увеличится',
            'Уменьшится',
            'Не изменится',
            'Станет равным нулю'
          ],
          correctIndex: 1,
          explanation:
              'По формуле p = F / S при неизменной силе увеличение площади опоры уменьшает давление.',
        );
      }
    }

    if (subject == 'Химия') {
      if (normalized.contains('первоначальные химические понятия')) {
        return const _Question(
          prompt: 'Что из перечисленного является смесью?',
          options: ['Кислород', 'Медь', 'Дистиллированная вода', 'Воздух'],
          correctIndex: 3,
          explanation:
              'Воздух — смесь газов, главным образом азота и кислорода, с небольшими количествами других компонентов.',
        );
      }
      if (normalized.contains('периодический закон')) {
        return const _Question(
          prompt:
              'Сколько протонов в ядре нейтрального атома кислорода с порядковым номером 8?',
          options: ['6', '8', '10', '16'],
          correctIndex: 1,
          explanation:
              'Порядковый номер элемента равен заряду ядра и числу протонов. У кислорода он равен 8.',
        );
      }
    }

    if (subject == 'История') {
      if (normalized.contains('древняя греция')) {
        return const _Question(
          prompt: 'Как назывался город-государство в Древней Греции?',
          options: ['Полис', 'Провинция', 'Империя', 'Вотчина'],
          correctIndex: 0,
          explanation:
              'Полис — самостоятельная община-город и прилегающая к нему территория со своими законами и управлением.',
        );
      }
      if (normalized.contains('великая отечественная война')) {
        return const _Question(
          prompt: 'В каком году началась Великая Отечественная война?',
          options: ['1939', '1941', '1943', '1945'],
          correctIndex: 1,
          explanation:
              'Великая Отечественная война началась 22 июня 1941 года.',
        );
      }
    }

    if (subject == 'География') {
      if (normalized.contains('план местности')) {
        return const _Question(
          prompt:
              'На плане масштаба 1:10 000 расстояние равно 2 см. Каково расстояние на местности?',
          options: ['20 м', '100 м', '200 м', '2 км'],
          correctIndex: 2,
          explanation:
              '1 см соответствует 10 000 см (100 м), значит 2 см соответствуют 200 м.',
        );
      }
      if (normalized.contains('географическое положение россии')) {
        return const _Question(
          prompt: 'На каком материке расположена Россия?',
          options: ['Африка', 'Евразия', 'Австралия', 'Южная Америка'],
          correctIndex: 1,
          explanation:
              'Россия расположена в северной части материка Евразия, в Европе и Азии.',
        );
      }
    }

    if (subject == 'Информатика') {
      if (normalized.contains('алгоритм')) {
        return const _Question(
          prompt:
              'Какое свойство алгоритма означает, что он должен завершиться за конечное число шагов?',
          options: [
            'Массовость',
            'Результативность',
            'Дискретность',
            'Понятность'
          ],
          correctIndex: 1,
          explanation:
              'Результативность означает, что выполнение алгоритма за конечное число шагов приводит к результату.',
        );
      }
      if (normalized.contains('системы счисления')) {
        return const _Question(
          prompt: 'Чему равно число 101₂ в десятичной системе счисления?',
          options: ['3', '4', '5', '6'],
          correctIndex: 2,
          explanation: '101₂ = 1·2² + 0·2¹ + 1·2⁰ = 4 + 1 = 5.',
        );
      }
    }

    if (subject == 'Окружающий мир' &&
        normalized.contains('природа живая и неживая')) {
      return const _Question(
        prompt: 'Что относится к живой природе?',
        options: ['Гранит', 'Облако', 'Берёза', 'Река'],
        correctIndex: 2,
        explanation:
            'Берёза — живой организм: она растёт, дышит, питается и размножается.',
      );
    }

    if (subject == 'Татарский язык') {
      if (normalized.contains('алфавит') || normalized.contains('звуки')) {
        return const _Question(
          prompt: 'В каком слове есть особая татарская буква Ә?',
          options: ['әни', 'китап', 'су', 'кош'],
          correctIndex: 0,
          explanation:
              'В слове әни (мама) первая буква — Ә, особая буква татарского алфавита.',
        );
      }
      if (normalized.contains('гласные и согласные')) {
        return const _Question(
          prompt: 'Какой звук является гласным в слове «бала»?',
          options: ['б', 'л', 'а', 'все звуки согласные'],
          correctIndex: 2,
          explanation:
              'Звук а произносится голосом без преграды, поэтому он гласный.',
        );
      }
      if (normalized.contains('слоги')) {
        return const _Question(
          prompt: 'Сколько слогов в слове «әни»?',
          options: ['Один', 'Два', 'Три', 'Четыре'],
          correctIndex: 1,
          explanation: 'Ә-ни: в слове два гласных звука, значит, два слога.',
        );
      }
      if (normalized.contains('единственное и множественное число')) {
        return const _Question(
          prompt:
              'Как образовать множественное число слова «дәфтәр» (тетрадь)?',
          options: ['дәфтәрләр', 'дәфтәрлар', 'дәфтәрчы', 'дәфтәрдә'],
          correctIndex: 0,
          explanation:
              'В слове дәфтәр мягкие гласные, поэтому используется вариант окончания -ләр: дәфтәрләр.',
        );
      }
      if (normalized.contains('имя существительное')) {
        return const _Question(
          prompt: 'Какой вопрос подходит к слову «укытучы» (учитель)?',
          options: [
            'нәрсә? (что?)',
            'кем? (кто?)',
            'ничек? (как?)',
            'кайда? (где?)'
          ],
          correctIndex: 1,
          explanation:
              'Укытучы называет человека, поэтому к нему задают вопрос кем? (кто?).',
        );
      }
    }

    if (subject == 'Татарская литература') {
      if (normalized.contains('народные сказки') ||
          normalized.contains('народное творчество') ||
          normalized.contains('фольклор')) {
        return const _Question(
          prompt: 'Что относится к устному народному творчеству?',
          options: [
            'Пословица',
            'Инструкция к прибору',
            'Расписание уроков',
            'Объявление'
          ],
          correctIndex: 0,
          explanation:
              'Пословицы относятся к фольклору и передают народную мудрость в краткой форме.',
        );
      }
      if (normalized.contains('загадки')) {
        return const _Question(
          prompt: 'Что помогает найти ответ на загадку?',
          options: [
            'Случайное число',
            'Образные признаки и подсказки',
            'Имя автора учебника',
            'Номер страницы'
          ],
          correctIndex: 1,
          explanation:
              'Загадка описывает предмет или явление через признаки, по которым читатель отгадывает ответ.',
        );
      }
      if (normalized.contains('стих') || normalized.contains('поэз')) {
        return const _Question(
          prompt: 'Как называется созвучие окончаний стихотворных строк?',
          options: ['Сюжет', 'Рифма', 'Портрет', 'Диалог'],
          correctIndex: 1,
          explanation: 'Рифма — созвучие окончаний строк стихотворения.',
        );
      }
      if (normalized.contains('тема и основная мысль') ||
          normalized.contains('основная мысль')) {
        return const _Question(
          prompt: 'Что помогает определить основную мысль произведения?',
          options: [
            'Только число страниц',
            'Смысл текста и поступки героев',
            'Цвет обложки',
            'Размер шрифта'
          ],
          correctIndex: 1,
          explanation:
              'Основную мысль формулируют по смыслу произведения, опираясь на события и поступки персонажей.',
        );
      }
      if (normalized.contains('героя')) {
        return const _Question(
          prompt:
              'На чём следует основывать характеристику литературного героя?',
          options: [
            'На догадках без текста',
            'На его поступках и речи в произведении',
            'На цвете книги',
            'На количестве глав'
          ],
          correctIndex: 1,
          explanation:
              'Характер героя раскрывается через его поступки, речь, мысли и отношения с другими персонажами.',
        );
      }
    }

    return null;
  }
}

class _VictoryCelebration extends StatefulWidget {
  const _VictoryCelebration();

  @override
  State<_VictoryCelebration> createState() => _VictoryCelebrationState();
}

class _VictoryCelebrationState extends State<_VictoryCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();

  @override
  void initState() {
    super.initState();
    // Салют играет несколько циклов и останавливается, чтобы экран победы
    //не мешал навигации и завершению тестов.
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _cycles = (_cycles + 1) % 4;
        if (_cycles == 0) {
          _controller.stop();
        } else {
          _controller.forward(from: 0);
        }
      }
    });
  }

  int _cycles = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final random = math.Random(42);
            return CustomPaint(
              painter: _StarConfettiPainter(_controller.value, random),
            );
          },
        ),
      ),
    );
  }
}

class _StarConfettiPainter extends CustomPainter {
  const _StarConfettiPainter(this.progress, this.random);

  final double progress;
  final math.Random random;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      const Color(0xFFFFC52F),
      const Color(0xFF1689F5),
      const Color(0xFF20B86A),
      const Color(0xFFFF8A24),
      const Color(0xFF7C4AE0),
      const Color(0xFFE95B68),
    ];
    for (var i = 0; i < 90; i++) {
      final startX = random.nextDouble() * size.width;
      final fall = ((progress + i * 0.017) % 1) * (size.height + 80) - 40;
      final x = startX + math.sin((i * 1.7) + progress * 8) * 14;
      final y = fall;
      final radius = 5 + (i % 5);
      final paint = Paint()..color = colors[i % colors.length];
      canvas.drawCircle(Offset(x, y), radius * .45, paint);
      _drawStar(canvas, Offset(x, y + 14), radius.toDouble(), paint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * .48;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StarConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _DraftSheet extends StatefulWidget {
  const _DraftSheet({
    required this.initialStrokes,
    required this.onChanged,
  });

  final List<_DraftStroke> initialStrokes;
  final ValueChanged<List<_DraftStroke>> onChanged;

  @override
  State<_DraftSheet> createState() => _DraftSheetState();
}

class _DraftSheetState extends State<_DraftSheet> {
  late List<_DraftStroke> _strokes;
  bool _eraser = false;

  @override
  void initState() {
    super.initState();
    _strokes = _copyStrokes(widget.initialStrokes);
  }

  List<_DraftStroke> _copyStrokes(List<_DraftStroke> source) => source
      .map((stroke) => _DraftStroke(
            eraser: stroke.eraser,
            points: List<Offset?>.of(stroke.points),
          ))
      .toList();

  void _notifyChanged() {
    widget.onChanged(_copyStrokes(_strokes));
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.of(context).size.height * .85,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Черновик',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Карандаш',
                    onPressed: () => setState(() => _eraser = false),
                    color: !_eraser ? Colors.indigo : Colors.blueGrey,
                    icon: const Icon(Icons.edit),
                  ),
                  IconButton(
                    tooltip: 'Ластик',
                    onPressed: () => setState(() => _eraser = true),
                    color: _eraser ? Colors.indigo : Colors.blueGrey,
                    icon: const Icon(Icons.auto_fix_high),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GestureDetector(
                onPanStart: (_) {
                  setState(() => _strokes.add(_DraftStroke(eraser: _eraser)));
                  _notifyChanged();
                },
                onPanUpdate: (details) {
                  if (_strokes.isEmpty) return;
                  setState(
                      () => _strokes.last.points.add(details.localPosition));
                  _notifyChanged();
                },
                onPanEnd: (_) {
                  if (_strokes.isNotEmpty) {
                    setState(() => _strokes.last.points.add(null));
                    _notifyChanged();
                  }
                },
                child: CustomPaint(
                  painter: _DraftPainter(_strokes),
                  size: Size.infinite,
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ClayButton(
                  onPressed: () {
                    setState(_strokes.clear);
                    _notifyChanged();
                  },
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.delete_outline, size: 18),
                    SizedBox(width: 6),
                    Text('Очистить'),
                  ]),
                ),
                ClayButton(
                  onPressed: () {
                    if (_strokes.isNotEmpty) {
                      setState(_strokes.removeLast);
                      _notifyChanged();
                    }
                  },
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.undo, size: 18),
                    SizedBox(width: 6),
                    Text('Отменить'),
                  ]),
                ),
                ClayButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Готово'),
                ),
              ],
            ),
            const SafeArea(top: false, child: SizedBox(height: 4)),
          ],
        ),
      );
}

class _DraftPainter extends CustomPainter {
  const _DraftPainter(this.strokes);

  final List<_DraftStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.eraser ? Colors.white : Colors.indigo
        ..strokeWidth = stroke.eraser ? 22 : 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (var i = 0; i < stroke.points.length - 1; i++) {
        final start = stroke.points[i];
        final end = stroke.points[i + 1];
        if (start != null && end != null) {
          canvas.drawLine(start, end, paint);
        }
      }
      if (stroke.points.length == 1 && stroke.points.first != null) {
        canvas.drawPoints(PointMode.points, [stroke.points.first!], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DraftPainter oldDelegate) => true;
}
