import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/widgets/clay_card.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final games = <(String, String, IconData, Color, bool)>[
      ('Дробный Слайсер', 'Делай целое на равные части и находи дроби', Icons.pie_chart_rounded, Colors.blue, true),
      ('Алхимик Элементов', 'Собирай молекулы и изучай реакции', Icons.science_rounded, Colors.green, false),
      ('Словесный Паркур', 'Собирай слова и тренируй грамотность', Icons.spellcheck_rounded, Colors.orange, false),
      ('Машина Времени', 'Расставляй исторические события по порядку', Icons.history_edu_rounded, Colors.deepPurple, false),
      ('Код Робота', 'Составляй алгоритмы и прокладывай маршруты', Icons.smart_toy_rounded, Colors.teal, false),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClayCard(
          color: const Color(0xFF287FC4),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.sports_esports_rounded, color: Colors.white, size: 38),
              SizedBox(height: 8),
              Text('Учимся играя!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              Text('Выбирай игру, выполняй задания и набирай очки.', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final game in games)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  radius: 25,
                  backgroundColor: game.$4.withOpacity(.14),
                  child: Icon(game.$3, color: game.$4, size: 28),
                ),
                title: Text(game.$1, style: const TextStyle(fontWeight: FontWeight.w900)),
                subtitle: Text(game.$2),
                trailing: Icon(game.$5 ? Icons.play_circle_fill_rounded : Icons.lock_outline_rounded,
                    color: game.$5 ? Colors.blue : Colors.blueGrey),
                onTap: () {
                  if (game.$5) {
                    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const FractionGameScreen()));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Эта игра готовится. Сначала открыта тренировка по дробям.')),
                    );
                  }
                },
              ),
            ),
          ),
      ],
    );
  }
}

class FractionGameScreen extends StatefulWidget {
  const FractionGameScreen({super.key});

  @override
  State<FractionGameScreen> createState() => _FractionGameScreenState();
}

class _FractionGameScreenState extends State<FractionGameScreen> {
  static const _rounds = <_FractionRound>[
    _FractionRound('Половина пиццы — это какая дробь?', 2, 1, ['1/2', '1/3', '1/4', '2/2'], 0,
        'Целое разделили на 2 равные части и взяли 1 часть. Это 1/2.'),
    _FractionRound('Закрашено три части из четырёх. Какая это дробь?', 4, 3, ['1/4', '3/4', '2/4', '3/3'], 1,
        'Знаменатель 4 показывает общее число равных частей, числитель 3 — сколько частей взяли.'),
    _FractionRound('Фигура разделена на три части. Взяли две. Найди дробь.', 3, 2, ['2/3', '1/3', '2/4', '3/2'], 0,
        'Две из трёх равных частей записывают дробью 2/3.'),
    _FractionRound('Четыре из восьми частей составляют…', 8, 4, ['1/4', '1/2', '3/8', '3/4'], 1,
        '4/8 сокращается на 4. Получаем 1/2 — половину целого.'),
    _FractionRound('Взяли две части из пяти. Выбери запись.', 5, 2, ['2/5', '3/5', '1/5', '2/3'], 0,
        'Числитель равен двум взятым частям, знаменатель — пяти всем частям.'),
  ];

  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _checked = false;

  _FractionRound get _round => _rounds[_index];

  void _choose(int value) {
    if (_checked) return;
    setState(() => _selected = value);
  }

  void _check() {
    if (_selected == null || _checked) return;
    setState(() {
      _checked = true;
      if (_selected == _round.correctIndex) _score += 10;
    });
  }

  void _next() {
    if (_index == _rounds.length - 1) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Игра завершена!'),
          content: Text('Твой результат: $_score из 50 очков. Отличная работа!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('В игры'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                setState(() {
                  _index = 0;
                  _score = 0;
                  _selected = null;
                  _checked = false;
                });
              },
              child: const Text('Ещё раз'),
            ),
          ],
        ),
      );
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _checked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Дробный Слайсер')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: Text('Раунд ${_index + 1} из ${_rounds.length}',
                  style: const TextStyle(fontWeight: FontWeight.w800))),
              Chip(avatar: const Icon(Icons.star_rounded, color: Colors.amber), label: Text('$_score очков')),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: (_index + 1) / _rounds.length),
          const SizedBox(height: 18),
          ClayCard(
            child: Column(
              children: [
                SizedBox(
                  width: 190,
                  height: 190,
                  child: CustomPaint(painter: _FractionPainter(_round.parts, _round.taken)),
                ),
                const SizedBox(height: 18),
                Text(_round.prompt, textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                IconButton(
                  tooltip: 'Прочитать задание',
                  onPressed: () => VoiceManager.instance.speak(
                    _round.prompt,
                    character: VoiceCharacter.owl,
                  ),
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _round.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: _checked && i == _round.correctIndex
                      ? Colors.green.shade100
                      : _checked && i == _selected
                          ? Colors.red.shade100
                          : _selected == i
                              ? const Color(0xFFEAF4FF)
                              : null,
                  side: BorderSide(color: _selected == i ? Colors.blue : Colors.blueGrey.shade200,
                      width: _selected == i ? 2 : 1),
                ),
                onPressed: () => _choose(i),
                child: Text(_round.options[i], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ),
          if (_checked)
            ClayCard(
              color: _selected == _round.correctIndex ? const Color(0xFFE7F7EC) : const Color(0xFFFFF0E8),
              child: Text(_round.explanation),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          onPressed: _selected == null ? null : (_checked ? _next : _check),
          child: Text(_checked
              ? (_index == _rounds.length - 1 ? 'Завершить игру' : 'Следующий раунд')
              : 'Проверить ответ'),
        ),
      ),
    );
  }
}

class _FractionRound {
  const _FractionRound(this.prompt, this.parts, this.taken, this.options, this.correctIndex, this.explanation);

  final String prompt;
  final int parts;
  final int taken;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class _FractionPainter extends CustomPainter {
  const _FractionPainter(this.parts, this.taken);

  final int parts;
  final int taken;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 5;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final fill = Paint()..style = PaintingStyle.fill;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.white;
    for (var i = 0; i < parts; i++) {
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(rect, -1.57079632679 + i * 6.28318530718 / parts,
            6.28318530718 / parts, false)
        ..close();
      fill.color = i < taken ? const Color(0xFF348ED0) : const Color(0xFFDCEAF5);
      canvas.drawPath(path, fill);
      canvas.drawPath(path, line);
    }
    canvas.drawCircle(center, radius, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF287FC4));
  }

  @override
  bool shouldRepaint(covariant _FractionPainter oldDelegate) =>
      oldDelegate.parts != parts || oldDelegate.taken != taken;
}
