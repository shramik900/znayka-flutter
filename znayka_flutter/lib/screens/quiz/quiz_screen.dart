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
  const QuizScreen({super.key, required this.subject, required this.topic});

  final String subject;
  final String topic;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _answer = -1;
  bool _checked = false;
  bool _savedResult = false;

  _Question? get _question => _questionFor(widget.subject, widget.topic);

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

  Widget _buildQuestion(_Question question) => Padding(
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
            const Spacer(),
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

  _Question? _questionFor(String subject, String topic) {
    final bank = <String, Map<String, _Question>>{
      'Математика': {
        'Сложение и вычитание': const _Question(
          prompt: 'Сколько будет 8 + 5?',
          options: ['12', '13', '14', '15'],
          correctIndex: 1,
          explanation: 'К восьми прибавляем пять: 8 + 5 = 13.',
        ),
        'Умножение и деление': const _Question(
          prompt: 'Сколько будет 6 × 7?',
          options: ['36', '40', '42', '48'],
          correctIndex: 2,
          explanation: 'Шесть групп по семь: 6 × 7 = 42.',
        ),
        'Доли и дроби': const _Question(
          prompt: 'Сколько будет 1/4 + 1/4?',
          options: ['1/4', '1/2', '3/4', '1'],
          correctIndex: 1,
          explanation: 'Знаменатель одинаковый: складываем числители. 1/4 + 1/4 = 2/4 = 1/2.',
        ),
        'Действия с числами': const _Question(
          prompt: 'Вычисли: 18 − 7.',
          options: ['9', '10', '11', '12'],
          correctIndex: 2,
          explanation: '18 − 7 = 11.',
        ),
        'Уравнения': const _Question(
          prompt: 'Найди x: x + 3 = 8.',
          options: ['3', '4', '5', '6'],
          correctIndex: 2,
          explanation: 'Переносим 3 вычитанием: x = 8 − 3 = 5.',
        ),
        'Геометрические величины': const _Question(
          prompt: 'Сторона квадрата равна 4 см. Чему равен его периметр?',
          options: ['8 см', '12 см', '16 см', '20 см'],
          correctIndex: 2,
          explanation: 'У квадрата четыре равные стороны: P = 4 × 4 = 16 см.',
        ),
      },
      'Русский язык': {
        'Части речи': const _Question(
          prompt: 'Какое слово является именем существительным?',
          options: ['Бежать', 'Красивый', 'Книга', 'Быстро'],
          correctIndex: 2,
          explanation: 'Существительное называет предмет и отвечает на вопросы «кто?» или «что?». Книга — что?',
        ),
        'Состав слова': const _Question(
          prompt: 'В каком слове корень —лес-?',
          options: ['Лесной', 'Лестница', 'Лесенка (от лес)', 'Лесной и лесенка'],
          correctIndex: 3,
          explanation: 'В словах «лесной» и «лесенка» корень -лес-. Слово «лестница» имеет другой корень.',
        ),
        'Правописание': const _Question(
          prompt: 'Выбери правильное написание.',
          options: ['Чюдо', 'Чудо', 'Чюда', 'Чюддо'],
          correctIndex: 1,
          explanation: 'В сочетании чу пишется буква у: чудо.',
        ),
        'Предложение и текст': const _Question(
          prompt: 'Что обычно выражает законченную мысль?',
          options: ['Слог', 'Звук', 'Предложение', 'Буква'],
          correctIndex: 2,
          explanation: 'Предложение служит для выражения законченной мысли.',
        ),
      },
    };
    return bank[subject]?[topic];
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
