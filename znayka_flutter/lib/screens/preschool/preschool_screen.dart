import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';

class PreschoolScreen extends StatefulWidget {
  const PreschoolScreen({super.key});

  @override
  State<PreschoolScreen> createState() => _PreschoolScreenState();
}

class _PreschoolScreenState extends State<PreschoolScreen> {
  int _age = 1;
  int _stars = 0;
  bool _pictureMode = false;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
  }

  static const _ages = ['2–3 года', '3–4 года', '4–5 лет', '5–7 лет'];
  static const _activities = <_PreschoolActivity>[
    _PreschoolActivity('Буквы и звуки', '🔤', Color(0xFFFFE7A8), [
      _PreschoolQuestion('На какую букву начинается слово «Аист»?', ['А', 'О', 'У'], 0, 'Аист начинается со звука [а].'),
      _PreschoolQuestion('Найди букву, с которой начинается слово «Мама»', ['С', 'М', 'Т'], 1, 'Мама начинается с буквы М.'),
    ]),
    _PreschoolActivity('Считаем вместе', '🔢', Color(0xFFDDF4E5), [
      _PreschoolQuestion('Сколько будет 2 яблока и ещё 1 яблоко?', ['2', '3', '4'], 1, 'Два и ещё одно — всего три яблока.'),
      _PreschoolQuestion('Какое число идёт после 4?', ['3', '5', '7'], 1, 'После четырёх идёт пять.'),
    ]),
    _PreschoolActivity('Логика и внимание', '🧩', Color(0xFFE9DFFF), [
      _PreschoolQuestion('Что лишнее: кошка, собака, морковь?', ['Кошка', 'Собака', 'Морковь'], 2, 'Кошка и собака — животные, морковь — овощ.'),
      _PreschoolQuestion('Продолжи ряд: круг, квадрат, круг, ...', ['Круг', 'Квадрат', 'Треугольник'], 1, 'Фигуры чередуются: круг, квадрат.'),
    ]),
    _PreschoolActivity('Мир вокруг нас', '🌱', Color(0xFFDDF2F7), [
      _PreschoolQuestion('Что нужно растению, чтобы расти?', ['Вода и свет', 'Игрушки', 'Телефон'], 0, 'Растениям нужны вода, свет, воздух и подходящая почва.'),
      _PreschoolQuestion('Кто из этих животных живёт в воде?', ['Лиса', 'Рыба', 'Заяц'], 1, 'Рыбы живут в воде и дышат с помощью жабр.'),
    ]),
    _PreschoolActivity('Цвета и формы', '🎨', Color(0xFFFFE1E5), [
      _PreschoolQuestion('Какого цвета обычно спелый банан?', ['Синий', 'Жёлтый', 'Фиолетовый'], 1, 'Спелый банан обычно жёлтый.'),
      _PreschoolQuestion('У какой фигуры три угла?', ['Круг', 'Квадрат', 'Треугольник'], 2, 'У треугольника три угла и три стороны.'),
    ]),
    _PreschoolActivity('Татарский язык', '🌺', Color(0xFFFFEAD8), [
      _PreschoolQuestion('Как по-татарски сказать «мама»?', ['әни', 'су', 'мәктәп'], 0, '«Әни» означает «мама».'),
      _PreschoolQuestion('Как звучит приветствие «Здравствуйте» по-татарски?', ['Сау бул', 'Исәнмесез', 'Рәхмәт'], 1, '«Исәнмесез» — вежливое приветствие.'),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Знайка Малыш')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEAF5FF), Color(0xFFF7F3FF), Color(0xFFFFF5ED)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: const [BoxShadow(color: Color(0x18345B91), blurRadius: 18, offset: Offset(0, 7))],
              ),
              child: Row(
                children: [
                  const Text('🤖', style: TextStyle(fontSize: 54)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Привет, исследователь!', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF183B70))),
                        const SizedBox(height: 5),
                        const Text('Давай играть и узнавать новое!', style: TextStyle(color: Color(0xFF526A8C))),
                        Text('⭐ Звёзды: $_stars', key: const ValueKey('preschool-stars'), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFB17A00))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text('Выбери возраст', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 9),
            Wrap(
              spacing: 8,
              children: List.generate(_ages.length, (index) => ChoiceChip(
                label: Text(_ages[index]),
                selected: _age == index,
                onSelected: (_) => setState(() { _age = index; if (index == 0) _pictureMode = true; }),
              )),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _pictureMode,
              onChanged: (value) => setState(() => _pictureMode = value),
              title: const Text('Я пока не читаю', style: TextStyle(fontWeight: FontWeight.w900)),
              subtitle: const Text('Картинки и голосовые подсказки вместо текста'),
              secondary: const Text('🔊', style: TextStyle(fontSize: 28)),
            ),
            const SizedBox(height: 8),
            const Text('Чему будем учиться?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            ..._activities.map((activity) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: activity.color,
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  key: ValueKey('preschool-${activity.title}'),
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => _openActivity(activity, pictureMode: _pictureMode),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                    child: Row(
                      children: [
                        Text(activity.emoji, style: const TextStyle(fontSize: 34)),
                        const SizedBox(width: 14),
                        Expanded(child: Text(activity.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF243B5C)))),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 17, color: Color(0xFF536A89)),
                      ],
                    ),
                  ),
                ),
              ),
            )),
            const SizedBox(height: 8),
            const Text('Короткие занятия с подсказками. Взрослый может заниматься вместе с ребёнком.', style: TextStyle(fontSize: 12, color: Color(0xFF62748D))),
          ],
        ),
      ),
    );
  }

  Future<void> _openActivity(_PreschoolActivity activity, {required bool pictureMode}) async {
    final earned = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PreschoolActivitySheet(activity: activity, pictureMode: pictureMode),
    );
    if (earned == true && mounted) {
      await SaveManager.instance.addStars(1);
      if (mounted) setState(() => _stars = SaveManager.instance.stars);
    }
  }
}

class _PreschoolActivity {
  const _PreschoolActivity(this.title, this.emoji, this.color, this.questions);
  final String title;
  final String emoji;
  final Color color;
  final List<_PreschoolQuestion> questions;
}

class _PreschoolQuestion {
  const _PreschoolQuestion(this.prompt, this.answers, this.correctIndex, this.explanation);
  final String prompt;
  final List<String> answers;
  final int correctIndex;
  final String explanation;
}

class _PreschoolActivitySheet extends StatefulWidget {
  const _PreschoolActivitySheet({required this.activity, required this.pictureMode});
  final _PreschoolActivity activity;
  final bool pictureMode;

  @override
  State<_PreschoolActivitySheet> createState() => _PreschoolActivitySheetState();
}

class _PreschoolActivitySheetState extends State<_PreschoolActivitySheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakQuestion());
  }

  Future<void> _speakQuestion() async {
    if (!mounted) return;
    try {
      await VoiceManager.instance.speak(
        widget.activity.questions[_questionIndex].prompt,
      );
    } catch (_) {
      // Voice output is an enhancement; the activity remains usable if TTS
      // is unavailable on the current device or in a test environment.
    }
  }

  Future<void> _stopVoice() async {
    try {
      await VoiceManager.instance.stop();
    } catch (_) {
      // Do not block navigation when the platform voice service is unavailable.
    }
  }

  @override
  void dispose() {
    _stopVoice();
    super.dispose();
  }

  String _questionPicture(String prompt) {
    if (prompt.contains('Аист')) return '🐦';
    if (prompt.contains('Мама')) return '👩‍👧';
    if (prompt.contains('яблока')) return '🍎';
    if (prompt.contains('число')) return '🔢';
    if (prompt.contains('лишнее')) return '🐱 🐶 🥕';
    if (prompt.contains('Продолжи ряд')) return '🔵 🟦 🔵 ❓';
    if (prompt.contains('растению')) return '🌱';
    if (prompt.contains('живёт в воде')) return '🐟';
    if (prompt.contains('банан')) return '🍌';
    if (prompt.contains('три угла')) return '🔺';
    if (prompt.contains('татарски')) return '🌺';
    if (prompt.contains('приветствие')) return '👋';
    return '✨';
  }

  String _answerPicture(String answer) {
    const pictures = <String, String>{
      'А':'🦢', 'О':'🐙', 'У':'☂️', 'С':'🐘', 'М':'🐻', 'Т':'🐯',
      '2':'🍎🍎', '3':'🍎🍎🍎', '4':'🍎🍎🍎🍎',
      'Кошка':'🐱', 'Собака':'🐶', 'Морковь':'🥕',
      'Круг':'🔵', 'Квадрат':'🟦', 'Треугольник':'🔺',
      'Вода и свет':'💧☀️', 'Игрушки':'🧸', 'Телефон':'📱',
      'Лиса':'🦊', 'Рыба':'🐟', 'Заяц':'🐰',
      'Синий':'🔵', 'Жёлтый':'🟡', 'Фиолетовый':'🟣',
      'әни':'👩', 'су':'💧', 'мәктәп':'🏫',
      'Сау бул':'👋', 'Исәнмесез':'🤝', 'Рәхмәт':'❤️',
    };
    return pictures[answer] ?? '✨';
  }
  int _questionIndex = 0;
  int? _selected;
  bool _checked = false;
  int _correct = 0;

  @override
  Widget build(BuildContext context) {
    final question = widget.activity.questions[_questionIndex];
    final isCorrect = _selected == question.correctIndex;
    final isLast = _questionIndex == widget.activity.questions.length - 1;
    return SafeArea(
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.82),
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Text(widget.activity.emoji, style: const TextStyle(fontSize: 30)),
              const SizedBox(width: 10),
              Expanded(child: Text(widget.activity.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900))),
              IconButton(
                onPressed: () {
                  Navigator.pop(context, _correct == widget.activity.questions.length);
                },
                icon: const Icon(Icons.close),
              ),
            ]),
            Text('Задание ${_questionIndex + 1} из ${widget.activity.questions.length}', style: const TextStyle(color: Colors.blueGrey)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: widget.pictureMode
                    ? Semantics(
                        label: question.prompt,
                        excludeSemantics: true,
                        child: Container(
                          key: const ValueKey('preschool-picture-prompt'),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            _questionPicture(question.prompt),
                            style: const TextStyle(fontSize: 48),
                          ),
                        ),
                      )
                    : Text(
                        question.prompt,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
              IconButton(
                tooltip: 'Послушать задание',
                onPressed: _speakQuestion,
                icon: const Icon(Icons.volume_up_rounded, size: 30),
              ),
            ]),
            const SizedBox(height: 12),
            ...List.generate(question.answers.length, (index) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                key: ValueKey('preschool-answer-$index'),
                onPressed: _checked ? null : () => setState(() => _selected = index),
                style: OutlinedButton.styleFrom(
                  backgroundColor: _selected == index ? const Color(0xFFEAF3FF) : Colors.white,
                  side: BorderSide(color: _selected == index ? const Color(0xFF2785DF) : const Color(0xFFD6E0ED), width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                child: Semantics(
                  label: question.answers[index],
                  button: true,
                  selected: _selected == index,
                  excludeSemantics: true,
                  child: Text(
                    widget.pictureMode
                        ? _answerPicture(question.answers[index])
                        : question.answers[index],
                    style: TextStyle(
                      fontSize: widget.pictureMode ? 34 : 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            )),
            if (_checked) Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                '${isCorrect ? 'Молодец! Верно! ⭐' : 'Попробуем ещё раз в следующий раз.'} ${question.explanation}',
                key: const ValueKey('preschool-feedback'),
                style: TextStyle(fontWeight: FontWeight.w700, color: isCorrect ? Colors.green.shade700 : Colors.deepOrange.shade700),
              ),
            ),
            FilledButton(
              onPressed: _selected == null ? null : () {
                if (!_checked) {
                  setState(() {
                    _checked = true;
                    if (isCorrect) _correct++;
                  });
                } else if (isLast) {
                  Navigator.pop(context, _correct == widget.activity.questions.length);
                } else {
                  setState(() {
                    _questionIndex++;
                    _selected = null;
                    _checked = false;
                  });
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _speakQuestion(),
                  );
                }
              },
              child: Text(!_checked ? 'Проверить' : isLast ? 'Завершить' : 'Дальше'),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
