import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/widgets/glass_card.dart';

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
      _PreschoolQuestion('На какую букву начинается слово «Аист»?',
          ['А', 'О', 'У'], 0, 'Аист начинается со звука [а].'),
      _PreschoolQuestion('Найди букву, с которой начинается слово «Мама»',
          ['С', 'М', 'Т'], 1, 'Мама начинается с буквы М.'),
    ]),
    _PreschoolActivity('Считаем вместе', '🔢', Color(0xFFDDF4E5), [
      _PreschoolQuestion('Сколько будет 2 яблока и ещё 1 яблоко?',
          ['2', '3', '4'], 1, 'Два и ещё одно — всего три яблока.'),
      _PreschoolQuestion('Какое число идёт после 4?', ['3', '5', '7'], 1,
          'После четырёх идёт пять.'),
    ]),
    _PreschoolActivity('Логика и внимание', '🧩', Color(0xFFE9DFFF), [
      _PreschoolQuestion(
          'Что лишнее: кошка, собака, морковь?',
          ['Кошка', 'Собака', 'Морковь'],
          2,
          'Кошка и собака — животные, морковь — овощ.'),
      _PreschoolQuestion(
          'Продолжи ряд: круг, квадрат, круг, ...',
          ['Круг', 'Квадрат', 'Треугольник'],
          1,
          'Фигуры чередуются: круг, квадрат.'),
    ]),
    _PreschoolActivity('Мир вокруг нас', '🌱', Color(0xFFDDF2F7), [
      _PreschoolQuestion(
          'Что нужно растению, чтобы расти?',
          ['Вода и свет', 'Игрушки', 'Телефон'],
          0,
          'Растениям нужны вода, свет, воздух и подходящая почва.'),
      _PreschoolQuestion(
          'Кто из этих животных живёт в воде?',
          ['Лиса', 'Рыба', 'Заяц'],
          1,
          'Рыбы живут в воде и дышат с помощью жабр.'),
    ]),
    _PreschoolActivity('Цвета и формы', '🎨', Color(0xFFFFE1E5), [
      _PreschoolQuestion('Какого цвета обычно спелый банан?',
          ['Синий', 'Жёлтый', 'Фиолетовый'], 1, 'Спелый банан обычно жёлтый.'),
      _PreschoolQuestion(
          'У какой фигуры три угла?',
          ['Круг', 'Квадрат', 'Треугольник'],
          2,
          'У треугольника три угла и три стороны.'),
    ]),
    _PreschoolActivity('Татарский язык', '🌺', Color(0xFFFFEAD8), [
      _PreschoolQuestion('Как по-татарски сказать «мама»?',
          ['әни', 'су', 'мәктәп'], 0, '«Әни» означает «мама».'),
      _PreschoolQuestion(
          'Как звучит приветствие «Здравствуйте» по-татарски?',
          ['Сау бул', 'Исәнмесез', 'Рәхмәт'],
          1,
          '«Исәнмесез» — вежливое приветствие.'),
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
            GlassCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 26,
              opacity: 0.72,
              blur: 12,
              child: Row(
                children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset('assets/images/3d/robot_white.png',
                          width: 88,
                          height: 88,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorBuilder: (_, __, ___) => Image.asset(
                              'assets/images/figma/b927293c8fcb9b9220269ffafee11a2218dacebe.png',
                              width: 92,
                              height: 92,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                  Icons.child_care_rounded,
                                  size: 62,
                                  color: AppTheme.blue)))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Привет, исследователь!',
                            style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.navy)),
                        const SizedBox(height: 5),
                        const Text('Давай играть и узнавать новое!',
                            style: TextStyle(color: AppTheme.muted)),
                        Text('⭐ Звёзды: $_stars',
                            key: const ValueKey('preschool-stars'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFB17A00))),
                        const SizedBox(height: 4),
                        const Text(
                            'Нажми на карточку — робот Знайка подскажет!',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text('Выбери возраст',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.navy)),
            const SizedBox(height: 9),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                  _ages.length,
                  (index) => ClayButton(
                        key: ValueKey('preschool-age-$index'),
                        color:
                            _age == index ? AppTheme.blue : AppTheme.clayPanel,
                        foregroundColor:
                            _age == index ? Colors.white : AppTheme.ink,
                        borderRadius: 14,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        minSize: const Size(44, 40),
                        onPressed: () => setState(() {
                          _age = index;
                          if (index == 0) _pictureMode = true;
                        }),
                        child: Text(_ages[index],
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 14)),
                      )),
            ),
            const SizedBox(height: 12),
            ClayCard(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              onTap: () => setState(() => _pictureMode = !_pictureMode),
              child: Row(
                children: [
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Я пока не читаю',
                          style: TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 15)),
                      const SizedBox(height: 2),
                      const Text('Картинки и голосовые подсказки вместо текста',
                          style:
                              TextStyle(fontSize: 12, color: AppTheme.muted)),
                    ],
                  )),
                  Switch(
                    value: _pictureMode,
                    onChanged: (value) => setState(() => _pictureMode = value),
                    activeColor: AppTheme.blue,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text('Чему будем учиться?',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.navy)),
            const SizedBox(height: 10),
            ..._activities.map((activity) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ClayCard(
                    key: ValueKey('preschool-${activity.title}'),
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    onTap: () =>
                        _openActivity(activity, pictureMode: _pictureMode),
                    child: Row(
                      children: [
                        if (activity.imagePath != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              activity.imagePath!,
                              width: 62,
                              height: 62,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Container(
                                width: 62,
                                height: 62,
                                decoration: BoxDecoration(
                                    color: activity.color,
                                    borderRadius: BorderRadius.circular(16)),
                                child: Icon(_activityIcon(activity.title),
                                    color: AppTheme.navy, size: 30),
                              ),
                            ),
                          )
                        else
                          Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                                color: activity.color,
                                borderRadius: BorderRadius.circular(16)),
                            child: Icon(_activityIcon(activity.title),
                                color: AppTheme.navy, size: 30),
                          ),
                        const SizedBox(width: 14),
                        Expanded(
                            child: Text(activity.title,
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.ink))),
                        const Icon(Icons.arrow_forward_ios_rounded,
                            size: 17, color: AppTheme.blue),
                      ],
                    ),
                  ),
                )),
            const SizedBox(height: 8),
            const Text(
                'Короткие занятия с подсказками. Взрослый может заниматься вместе с ребёнком.',
                style: TextStyle(fontSize: 12, color: AppTheme.muted)),
          ],
        ),
      ),
    );
  }

  IconData _activityIcon(String title) {
    if (title.contains('Буквы')) return Icons.abc_rounded;
    if (title.contains('Считаем')) return Icons.calculate_rounded;
    if (title.contains('Логика')) return Icons.extension_rounded;
    if (title.contains('Мир')) return Icons.eco_rounded;
    if (title.contains('Цвета')) return Icons.palette_rounded;
    return Icons.translate_rounded;
  }

  Future<void> _openActivity(_PreschoolActivity activity,
      {required bool pictureMode}) async {
    final earned = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _PreschoolActivitySheet(activity: activity, pictureMode: pictureMode),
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

  String? get imagePath => switch (title) {
        'Буквы и звуки' =>
          'assets/images/figma/46c07f9032845d7e0a96da2e7b6565066459eca0.png',
        'Считаем вместе' =>
          'assets/images/figma/d76336e1c5f5419a88ed083549fc1fbe640ced95.png',
        'Логика и внимание' =>
          'assets/images/figma/603e3bfefb0841b9d7c958a504a23e52b665ef75.png',
        'Мир вокруг нас' =>
          'assets/images/figma/6cf29dea27352b193a3fdb79a08aef1d64f43c69.png',
        'Татарский язык' =>
          'assets/images/figma/4507fa495ba66eb2a9cc5d754692254259b8622e.png',
        _ => null,
      };
}

class _PreschoolQuestion {
  const _PreschoolQuestion(
      this.prompt, this.answers, this.correctIndex, this.explanation);
  final String prompt;
  final List<String> answers;
  final int correctIndex;
  final String explanation;
}

class _PreschoolActivitySheet extends StatefulWidget {
  const _PreschoolActivitySheet(
      {required this.activity, required this.pictureMode});
  final _PreschoolActivity activity;
  final bool pictureMode;

  @override
  State<_PreschoolActivitySheet> createState() =>
      _PreschoolActivitySheetState();
}

class _PreschoolActivitySheetState extends State<_PreschoolActivitySheet> {
  String _answerPicture(String answer) {
    const pictures = <String, String>{
      'А': '🦢',
      'О': '🐙',
      'У': '☂️',
      'С': '🐘',
      'М': '🐻',
      'Т': '🐯',
      '2': '🍎🍎',
      '3': '🍎🍎🍎',
      '4': '🍎🍎🍎🍎',
      'Кошка': '🐱',
      'Собака': '🐶',
      'Морковь': '🥕',
      'Круг': '🔵',
      'Квадрат': '🟦',
      'Треугольник': '🔺',
      'Вода и свет': '💧☀️',
      'Игрушки': '🧸',
      'Телефон': '📱',
      'Лиса': '🦊',
      'Рыба': '🐟',
      'Заяц': '🐰',
      'Синий': '🔵',
      'Жёлтый': '🟡',
      'Фиолетовый': '🟣',
      'әни': '👩',
      'су': '💧',
      'мәктәп': '🏫',
      'Сау бул': '👋',
      'Исәнмесез': '🤝',
      'Рәхмәт': '❤️',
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
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.82),
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Text(widget.activity.emoji,
                    style: const TextStyle(fontSize: 30)),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(widget.activity.title,
                        style: const TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w900))),
                ClayButton(
                  color: Colors.transparent,
                  foregroundColor: AppTheme.muted,
                  borderRadius: 14,
                  padding: EdgeInsets.zero,
                  minSize: const Size(40, 40),
                  onPressed: () => Navigator.pop(
                      context, _correct == widget.activity.questions.length),
                  child: const Icon(Icons.close, size: 22),
                ),
              ]),
              Text(
                  'Задание ${_questionIndex + 1} из ${widget.activity.questions.length}',
                  style: const TextStyle(color: Colors.blueGrey)),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                    child: Text(question.prompt,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800))),
                IconButton(
                    tooltip: 'Послушать задание',
                    onPressed: () =>
                        VoiceManager.instance.speak(question.prompt),
                    icon: const Icon(Icons.volume_up_rounded, size: 30)),
              ]),
              const SizedBox(height: 12),
              ...List.generate(
                  question.answers.length,
                  (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ClayButton(
                          key: ValueKey('preschool-answer-$index'),
                          color: _selected == index
                              ? const Color(0xFFEAF3FF)
                              : Colors.white,
                          foregroundColor: AppTheme.ink,
                          borderRadius: 16,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          minSize: const Size(48, 48),
                          onPressed: _checked
                              ? null
                              : () => setState(() => _selected = index),
                          child: Text(
                              widget.pictureMode
                                  ? _answerPicture(question.answers[index])
                                  : question.answers[index],
                              style: TextStyle(
                                  fontSize: widget.pictureMode ? 34 : 17,
                                  fontWeight: FontWeight.w800)),
                        ),
                      )),
              if (_checked)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    '${isCorrect ? 'Молодец! Верно! ⭐' : 'Попробуем ещё раз в следующий раз.'} ${question.explanation}',
                    key: const ValueKey('preschool-feedback'),
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isCorrect
                            ? Colors.green.shade700
                            : Colors.deepOrange.shade700),
                  ),
                ),
              ClayButton(
                color: AppTheme.blue,
                foregroundColor: Colors.white,
                borderRadius: 18,
                padding: const EdgeInsets.symmetric(vertical: 14),
                minSize: const Size(48, 48),
                onPressed: _selected == null
                    ? null
                    : () {
                        if (!_checked) {
                          setState(() {
                            _checked = true;
                            if (isCorrect) _correct++;
                          });
                        } else if (isLast) {
                          Navigator.pop(context,
                              _correct == widget.activity.questions.length);
                        } else {
                          setState(() {
                            _questionIndex++;
                            _selected = null;
                            _checked = false;
                          });
                        }
                      },
                child: Text(
                    !_checked
                        ? 'Проверить'
                        : isLast
                            ? 'Завершить'
                            : 'Дальше',
                    style: const TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
