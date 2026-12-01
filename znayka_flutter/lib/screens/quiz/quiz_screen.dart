import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';
import '../../core/widgets/clay_card.dart';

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

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.subject, required this.topic, required this.schoolClass});

  final String subject;
  final String topic;
  final int schoolClass;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _answer = -1;
  bool _checked = false;
  bool _savedResult = false;

  _Question? get _question => _questionFor(widget.subject, widget.topic, widget.schoolClass);

  @override
  Widget build(BuildContext context) {
    final question = _question;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Проверка знаний'),
        actions: [
          IconButton(
            tooltip: 'Черновик',
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => const _DraftSheet(),
            ),
            icon: const Icon(Icons.edit_note),
          ),
        ],
      ),
      body: question == null
          ? _notReady()
          : _buildQuestion(question),
    );
  }

  Widget _notReady() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.menu_book_rounded, size: 56, color: Colors.blueGrey),
              const SizedBox(height: 16),
              Text(
                widget.topic,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Для этой темы проверочное задание ещё готовится. '
                'Я не буду подменять его вопросом по другому предмету.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Вернуться к теме'),
              ),
            ],
          ),
        ),
      );

  Widget _buildQuestion(_Question question) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.subject,
              style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const LinearProgressIndicator(value: 1),
            const SizedBox(height: 24),
            ClayCard(
              child: Column(
                children: [
                  Text(
                    widget.topic,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    question.prompt,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                  IconButton(
                    tooltip: 'Прослушать вопрос',
                    onPressed: () => VoiceManager.instance.speak(
                      question.prompt,
                      character: VoiceCharacter.owl,
                    ),
                    icon: const Icon(Icons.volume_up),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < question.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: _checked && i == question.correctIndex
                        ? Colors.green.shade100
                        : _checked && i == _answer
                            ? Colors.red.shade100
                            : _answer == i
                                ? const Color(0xFFEAF4FF)
                                : null,
                    side: BorderSide(
                      color: _answer == i ? Colors.blue : Colors.blueGrey.shade200,
                      width: _answer == i ? 2 : 1,
                    ),
                  ),
                  onPressed: _checked ? null : () => setState(() => _answer = i),
                  child: Text(question.options[i], style: const TextStyle(fontSize: 18)),
                ),
              ),
            if (_checked) ...[
              const SizedBox(height: 8),
              ClayCard(
                color: _answer == question.correctIndex
                    ? const Color(0xFFE7F7EC)
                    : const Color(0xFFFFF0E8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _answer == question.correctIndex
                          ? 'Верно! Отличная работа!'
                          : 'Пока неверно. Разберём решение.',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    Text(question.explanation),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _answer < 0
                  ? null
                  : () async {
                      if (!_checked) {
                        setState(() => _checked = true);
                        if (!_savedResult) {
                          if (_answer == question.correctIndex) {
                            await SaveManager.instance.addStars(5);
                            await VoiceManager.instance.speak(
                              'Правильно! Отличная работа! Ты зарабатываешь звёзды!',
                              character: VoiceCharacter.owl,
                            );
                          } else {
                            await SaveManager.instance.addMistake(
                              '${widget.subject}: ${widget.topic} — ${question.prompt}',
                            );
                            await VoiceManager.instance.speak(
                              'Ничего страшного, давай разберём решение.',
                              character: VoiceCharacter.owl,
                            );
                          }
                          _savedResult = true;
                        }
                        if (mounted) setState(() {});
                      } else {
                        Navigator.pop(context);
                      }
                    },
              child: Text(_checked ? 'Завершить' : 'Проверить ответ'),
            ),
          ],
        ),
      );

  _Question? _questionFor(String subject, String topic, int grade) {
    final normalized = topic.toLowerCase();

    if (subject == 'Математика') {
      if (normalized.contains('сложение и вычитание')) {
        if (grade == 1) {
          return const _Question(
            prompt: 'Сколько будет 4 + 3?',
            options: ['6', '7', '8', '9'],
            correctIndex: 1,
            explanation: 'Если к четырём прибавить три, получится семь: 4 + 3 = 7.',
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
          explanation: 'Знаменатель одинаковый: складываем числители. 1/4 + 1/4 = 2/4 = 1/2.',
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
          explanation: 'Это одно из основных значений тригонометрических функций: sin 30° = 1/2.',
        );
      }
      if (normalized.contains('производн')) {
        return const _Question(
          prompt: 'Найди производную функции y = x².',
          options: ['x', '2x', 'x³', '2'],
          correctIndex: 1,
          explanation: 'По правилу степени производная xⁿ равна n·xⁿ⁻¹, поэтому (x²)′ = 2x.',
        );
      }
    }

    if (subject == 'Русский язык') {
      if (normalized.contains('части речи') || normalized.contains('существительное')) {
        return const _Question(
          prompt: 'Какое слово является именем существительным?',
          options: ['Бежать', 'Красивый', 'Книга', 'Быстро'],
          correctIndex: 2,
          explanation: 'Существительное называет предмет и отвечает на вопросы «кто?» или «что?». Книга — что?',
        );
      }
      if (normalized.contains('состав слова') ||
          normalized.contains('морфем') ||
          normalized.contains('корень')) {
        return const _Question(
          prompt: 'В какой паре слова являются однокоренными?',
          options: ['Лесной и лесник', 'Лес и лестница', 'Вода и водитель', 'Гора и гореть'],
          correctIndex: 0,
          explanation: 'Слова «лесной» и «лесник» имеют общий корень -лес- и связаны по смыслу.',
        );
      }
      if (normalized.contains('правописан') || normalized.contains('орфограф')) {
        return const _Question(
          prompt: 'Выбери слово, написанное правильно.',
          options: ['Чюдо', 'Чудо', 'Чюда', 'Чюддо'],
          correctIndex: 1,
          explanation: 'В сочетании ЧУ пишется буква У: чудо.',
        );
      }
      if (normalized.contains('предложен') || normalized.contains('синтаксис')) {
        return const _Question(
          prompt: 'Что обычно выражает законченную мысль?',
          options: ['Слог', 'Звук', 'Предложение', 'Буква'],
          correctIndex: 2,
          explanation: 'Предложение служит для выражения законченной мысли.',
        );
      }
    }
    return null;
  }
}

class _DraftSheet extends StatefulWidget {
  const _DraftSheet();

  @override
  State<_DraftSheet> createState() => _DraftSheetState();
}

class _DraftSheetState extends State<_DraftSheet> {
  final List<Offset?> _points = [];

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.of(context).size.height * .72,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Черновик', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            ),
            Expanded(
              child: GestureDetector(
                onPanUpdate: (details) => setState(() => _points.add(details.localPosition)),
                onPanEnd: (_) => setState(() => _points.add(null)),
                child: CustomPaint(
                  painter: _DraftPainter(_points),
                  size: Size.infinite,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(_points.clear),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Очистить'),
            ),
            SafeArea(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Свернуть черновик'),
              ),
            ),
          ],
        ),
      );
}

class _DraftPainter extends CustomPainter {
  const _DraftPainter(this.points);

  final List<Offset?> points;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.indigo
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DraftPainter oldDelegate) => true;
}
