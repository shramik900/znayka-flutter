import 'package:flutter/material.dart';
import 'package:znayka/core/services/voice_manager.dart';
import 'package:znayka/widgets/3d_card.dart';

class PreschoolScreen extends StatefulWidget {
  const PreschoolScreen({super.key});

  @override
  State<PreschoolScreen> createState() => _PreschoolScreenState();
}

class _PreschoolScreenState extends State<PreschoolScreen> {
  int _selectedAgeIndex = 1; // 3–4 года по умолчанию
  bool _isPictureMode = true; // для нечитающих детей

  static const _ages = ['2–3 года', '3–4 года', '4–5 лет', '5–7 лет'];

  // Описания модулей (вычисляются в initState, не являются const)
  late String _writingDesc;
  late String _colorsDesc;
  late String _countingDesc;
  late String _alphabetDesc;
  late String _animalsDesc;

  // 5 модулей для дошкольников
  final List<_PreschoolModule> _modules = [
    _PreschoolModule(
      id: 'writing',
      title: 'Волшебные прописи',
      emoji: '✏️',
      color: Color(0xFFFFE7A8),
      description: 'Обведите пальцем контур буквы или цифры. Над оформлением появятся звезды, а голос похвалит!',
    ),
    _PreschoolModule(
      id: 'colors',
      title: 'Цвета и формы',
      emoji: '🎨',
      color: Color(0xFFDDF4E5),
      description: 'Голос попросит найти цвет или фигуру среди кнопок ниже.',
    ),
    _PreschoolModule(
      id: 'counting',
      title: 'Весёлый счёт до 10',
      emoji: '🔢',
      color: Color(0xFFE9DFFF),
      description: 'Крупные объекты будут подсчитаны голосом. Тапайте, чтобы услышать цифру.',
    ),
    _PreschoolModule(
      id: 'alphabet',
      title: 'Говорящая азбука и слоги',
      emoji: '🔤',
      color: Color(0xFFFFE1E5),
      description: 'Нажмите на букву или слог, чтобы услышать звук и слово.',
    ),
    _PreschoolModule(
      id: 'animals',
      title: 'Найди лишнее и Мир животных',
      emoji: '🌿',
      color: Color(0xFFFFEAD8),
      description: 'Голос задаст вопрос. Выберите правильный ответ среди крупных картинок.',
    ),
  ];

  int _ageIndex = 1;
  bool _pictureMode = true;
  _PreschoolModule? _activeModule;
  bool _moduleActive = false;

  @override
  void initState() {
    super.initState();
    _writingDesc = 'Обведите пальцем контур буквы или цифры. Над оформлением появятся звезды, а голос похвалит!';
    _colorsDesc = 'Голос попросит найти цвет или фигуру среди кнопок ниже.';
    _countingDesc = 'Крупные объекты будут подсчитаны голосом. Тапайте, чтобы услышать цифру.';
    _alphabetDesc = 'Нажмите на букву или слог, чтобы услышать звук и слово.';
    _animalsDesc = 'Голос задаст вопрос. Выберите правильный ответ среди крупных картинок.';
    _ageIndex = 1;
    _pictureMode = true;
  }

  void _toggleAge(int index) {
    setState(() => _ageIndex = index);
  }

  void _togglePictureMode() {
    setState(() => _pictureMode = !_pictureMode);
  }

  void _startModule(String moduleId) {
    setState(() {
      _activeModule = _modules.firstWhere((m) => m.id == moduleId);
      _moduleActive = true;
    });
  }

  void _endModule() {
    setState(() {
      _activeModule = null;
      _moduleActive = false;
    });
  }

  // === Модуль 1: Волшебные прописи ===
  Widget _buildWritingModule() {
    final letters = [
      {'char': 'А', 'sound': 'А'},
      {'char': 'О', 'sound': 'О'},
      {'char': 'М', 'sound': 'М'},
      {'char': '1', 'sound': 'Одна'},
      {'char': '2', 'sound': 'Две'},
      {'char': '3', 'sound': 'Три'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Волшебные прописи',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF183B70)),
          ),
          const SizedBox(height: 12),
          Text(
            _writingDesc,
            style: TextStyle(fontSize: 14, color: Color(0xFF526A8C)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(letters.length, (index) {
              final letter = letters[index];
              return _WritingLetter(
                char: letter['char']!,
                onTap: () {
                  VoiceManager.instance.speak(letter['sound']!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Звезды ✨ для буквы А!')),
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _endModule,
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  // === Модуль 2: Цвета и формы ===
  Widget _buildColorsModule() {
    final colors = [
      {'name': 'Красный', 'color': Colors.red},
      {'name': 'Синий', 'color': Colors.blue},
      {'name': 'Зелёный', 'color': Colors.green},
      {'name': 'Желтый', 'color': Colors.yellow},
    ];

    final shapes = [
      {'name': 'Круг', 'emoji': '🔵'},
      {'name': 'Квадрат', 'emoji': '🟦'},
      {'name': 'Треугольник', 'emoji': '🔺'},
      {'name': 'Ромб', 'emoji': '🟥'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Цвета и формы',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF183B70)),
          ),
          const SizedBox(height: 12),
          Text(
            _colorsDesc,
            style: TextStyle(fontSize: 14, color: Color(0xFF526A8C)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ...List.generate(colors.length, (index) => _ColorButton(
                name: colors[index]['name'] as String,
                color: colors[index]['color'] as Color,
                onTap: () {
                  VoiceManager.instance.speak('Это цвет ${colors[index]['name']}');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Правильно!')),
                  );
                },
              )),
              ...List.generate(shapes.length, (index) => _ShapeButton(
                name: shapes[index]['name'] as String,
                emoji: shapes[index]['emoji'] as String,
                onTap: () {
                  VoiceManager.instance.speak('Это ${shapes[index]['name']}');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Правильно!')),
                  );
                },
              )),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _endModule,
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  // === Модуль 3: Весёлый счёт до 10 ===
  Widget _buildCountingModule() {
    final items = List.generate(10, (i) => {
      'count': i + 1,
      'emoji': i < 5 ? '🍎' : '⭐',
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Весёлый счёт до 10',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF183B70)),
          ),
          const SizedBox(height: 12),
          Text(
            _countingDesc,
            style: TextStyle(fontSize: 14, color: Color(0xFF526A8C)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: List.generate(10, (index) {
              final item = items[index];
              return _CountingItem(
                count: item['count'] as int,
                emoji: item['emoji'] as String,
                onTap: () {
                  VoiceManager.instance.speak('${item['count']}');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Это ${item['count']} предмет!')),
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _endModule,
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  // === Модуль 4: Говорящая азбука и слоги ===
  Widget _buildAlphabetModule() {
    final syllables = [
      {'syllable': 'МА', 'word': 'МАМА'},
      {'syllable': 'ПА', 'word': 'ПАПА'},
      {'syllable': 'КОТ', 'word': 'КОТ'},
      {'syllable': 'СО', 'word': 'СОЛНЦЕ'},
      {'syllable': 'ТА', 'word': 'ТАТАР'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Говорящая азбука и слоги',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF183B70)),
          ),
          const SizedBox(height: 12),
          Text(
            _alphabetDesc,
            style: TextStyle(fontSize: 14, color: Color(0xFF526A8C)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(syllables.length, (index) {
              final syll = syllables[index];
              return _SyllableButton(
                syllable: syll['syllable'] as String,
                word: syll['word'] as String,
                onTap: () {
                  VoiceManager.instance.speak(syll['syllable']!);
                  VoiceManager.instance.speak(syll['word']!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${syll['syllable']} — ${syll['word']}')),
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _endModule,
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  // === Модуль 5: Найди лишнее и Мир животных ===
  Widget _buildAnimalsModule() {
    final questions = [
      {
        'question': 'Какое животное лишнее?',
        'options': ['Лев', 'Тигр', 'Морковь', 'Енот'],
        'correct': 3,
        'explanation': 'Лев, Тигр и Енот — животные, а Морковь — овощ.',
      },
      {
        'question': 'Найдите домашнее животное',
        'options': ['Хомяк', 'Жаба', 'Сова', 'Ёж'],
        'correct': 0,
        'explanation': 'Хомяк — популярное домашнее питомец.',
      },
      {
        'question': 'Какое животное умеет лететь?',
        'options': ['Корова', 'Лошадь', 'Орел', 'Слон'],
        'correct': 2,
        'explanation': 'Орел — птица, которая умеет летать.',
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Найди лишнее и Мир животных',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF183B70)),
          ),
          const SizedBox(height: 12),
          Text(
            _animalsDesc,
            style: TextStyle(fontSize: 14, color: Color(0xFF526A8C)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ...List.generate(questions.length, (qIndex) => _AnimalQuestion(
            question: questions[qIndex]['question'] as String,
            options: (questions[qIndex]['options'] as List<dynamic>).cast<String>(),
            correctIndex: questions[qIndex]['correct'] as int,
            onAnswer: () {
              VoiceManager.instance.speak(questions[qIndex]['explanation'] as String);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Правильно!')),
              );
            },
          )),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _endModule,
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  Widget _buildAgeSelector() {
    return Card3D(
      padding: const EdgeInsets.all(12),
      radius: 16,
      child: Row(
        children: [
          const Text('Возраст:', style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(width: 8),
          Wrap(
            spacing: 8,
            children: List.generate(_ages.length, (index) => ChoiceChip(
              label: Text(_ages[index]),
              selected: _ageIndex == index,
              onSelected: (_) => _toggleAge(index),
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildPictureModeToggle() {
    return SwitchListTile(
      title: const Text('Картинки и голос вместо текста'),
      subtitle: const Text('Я пока не читаю'),
      value: _pictureMode,
      onChanged: (_) => _togglePictureMode(),
    );
  }

  Widget _buildModuleContent() {
    if (_activeModule!.id == 'writing') return _buildWritingModule();
    if (_activeModule!.id == 'colors') return _buildColorsModule();
    if (_activeModule!.id == 'counting') return _buildCountingModule();
    if (_activeModule!.id == 'alphabet') return _buildAlphabetModule();
    if (_activeModule!.id == 'animals') return _buildAnimalsModule();
    return const Center(child: Text('Модуль не найден'));
  }

  Widget _buildMainScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildAgeSelector(),
          const SizedBox(height: 12),
          _buildPictureModeToggle(),
          const SizedBox(height: 12),
          const Text(
            'Выберите модуль для занятия',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF183B70)),
          ),
          const SizedBox(height: 20),
          ..._modules.map((module) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card3D(
              key: module.id == 'alphabet'
                  ? const ValueKey('preschool-Буквы и звуки')
                  : ValueKey('preschool-${module.id}'),
              padding: const EdgeInsets.all(16),
              radius: 20,
              color: module.color,
              child: Row(
                children: [
                  Text(module.emoji, style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          module.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF183B70),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          module.description,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF526A8C)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF536A89)),
                ],
              ),
            ),
          )),
          const SizedBox(height: 20),
          const Text(
            'Модули разработаны для детей 3–7 лет без навыков чтения.',
            style: TextStyle(fontSize: 11, color: Color(0xFF62748D)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Дошкольники'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _endModule,
        ),
      ),
      body: _moduleActive && _activeModule != null
          ? _buildModuleContent()
          : _buildMainScreen(),
    );
  }
}

class _PreschoolModule {
  const _PreschoolModule({
    required this.id,
    required this.title,
    required this.emoji,
    required this.color,
    required this.description,
  });
  final String id;
  final String title;
  final String emoji;
  final Color color;
  final String description;
}

class _WritingLetter extends StatelessWidget {
  final String char;
  final VoidCallback onTap;
  const _WritingLetter({required this.char, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0xFF2785DF), width: 2),
        ),
        child: Center(
          child: Text(
            char,
            style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }
}

class _ColorButton extends StatelessWidget {
  final String name;
  final Color color;
  final VoidCallback onTap;
  const _ColorButton({required this.name, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            name,
            style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }
}

class _ShapeButton extends StatelessWidget {
  final String name;
  final String emoji;
  final VoidCallback onTap;
  const _ShapeButton({required this.name, required this.emoji, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0xFF2785DF), width: 2),
        ),
        child: Center(
          child: Text(
            emoji,
            style: const TextStyle(fontSize: 28),
          ),
        ),
      ),
    );
  }
}

class _CountingItem extends StatelessWidget {
  final int count;
  final String emoji;
  final VoidCallback onTap;
  const _CountingItem({required this.count, required this.emoji, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0xFF2785DF), width: 2),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                emoji,
                style: const TextStyle(fontSize: 32),
              ),
              const SizedBox(height: 4),
              Text(
                '$count',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyllableButton extends StatelessWidget {
  final String syllable;
  final String word;
  final VoidCallback onTap;
  const _SyllableButton({required this.syllable, required this.word, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0xFF2785DF), width: 2),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                syllable,
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                word,
                style: const TextStyle(fontSize: 12, color: Color(0xFF526A8C)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimalQuestion extends StatelessWidget {
  final String question;
  final List<String> options;
  final int correctIndex;
  final VoidCallback onAnswer;
  const _AnimalQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.onAnswer,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            question,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF183B70)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ...List.generate(options.length, (i) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () {
                if (i == correctIndex) {
                  VoiceManager.instance.speak('Верно!');
                  onAnswer();
                } else {
                  VoiceManager.instance.speak('Попробуйте еще раз.');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Попробуйте другой вариант.')),
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFF2785DF), width: 2),
                ),
                child: Text(
                  options[i],
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF183B70)),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }
}