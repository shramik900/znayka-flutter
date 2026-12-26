import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';
import '../../widgets/3d_card.dart';
import '../../widgets/game_app_bar.dart';

class PreschoolScreen extends StatefulWidget {
  const PreschoolScreen({super.key});

  @override
  State<PreschoolScreen> createState() => _PreschoolScreenState();
}

class _PreschoolScreenState extends State<PreschoolScreen> {
  int _age = 1;
  int _stars = 0;
  bool _pictureMode = false;
  bool _showVoiceButton = true;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
  }

  static const _ages = ['2–3', '3–4', '4–5', '5–7 лет'];
  static const _activities = <_PreschoolActivity>[
    _PreschoolActivity(
      'Волшебные прописи', 
      '✏️', 
      Color(0xFFFFE7A8),
      'Научись писать буквы и цифры!',
      [
        _PreschoolQuestion('Какая буква?', ['А', 'О', 'М', 'С'], 0, 'Это буква А! Молодец!'),
        _PreschoolQuestion('Какая буква?', ['К', 'Л', 'М', 'Т'], 2, 'Это буква М! Отлично!'),
        _PreschoolQuestion('Какая цифра?', ['1', '2', '3', '4'], 0, 'Это цифра 1! Молодец!'),
        _PreschoolQuestion('Какая цифра?', ['3', '4', '5', '6'], 2, 'Это цифра 5! Отлично!'),
      ],
    ),
    _PreschoolActivity(
      'Весёлый счёт до 10', 
      '🔢', 
      Color(0xFFDDF4E5),
      'Считай предметы и числа!',
      [
        _PreschoolQuestion('Сколько яблок?', ['🍎 🍎', '🍎 🍎 🍎', '🍎 🍎 🍎 🍎'], 1, 'Три яблока! Молодец!'),
        _PreschoolQuestion('Сколько звёзд?', ['⭐ ⭐', '⭐ ⭐ ⭐ ⭐', '⭐'], 1, 'Четыре звезды! Отлично!'),
        _PreschoolQuestion('Сколько ракет?', ['🚀', '🚀 🚀', '🚀 🚀 🚀'], 2, 'Три ракеты! Молодец!'),
        _PreschoolQuestion('Сколько шаров?', ['🔴 🔴 🔴', '🔵 🔵', '🔴 🔴 🔴 🔴'], 0, 'Три красных шара! Отлично!'),
      ],
    ),
    _PreschoolActivity(
      'Говорящая Азбука и Слоги', 
      '🔤', 
      Color(0xFFE9DFFF),
      'Буквы, звуки и первые слова!',
      [
        _PreschoolQuestion('Какая буква?', ['А 🍉', 'О 🚗', 'И 🌸'], 0, 'Это буква А! А-а-а-апельсин!'),
        _PreschoolQuestion('Какая буква?', ['М 🐻', 'К 🚒', 'Т 🌈'], 0, 'Это буква М! М-м-м-медведь!'),
        _PreschoolQuestion('Какой слог?', ['МА-МА', 'ПА-ПА', 'ТА-ТА'], 0, 'МА-МА! Мамочка тебя любит!'),
        _PreschoolQuestion('Какой слог?', ['КОТ', 'ТОК', 'ОТК'], 0, 'КОТ! Котик говорит мяу!'),
      ],
    ),
    _PreschoolActivity(
      'Цвета и фигуры', 
      '🎨', 
      Color(0xFFFFE1E5),
      'Учим цвета и формы!',
      [
        _PreschoolQuestion('Какого цвета банан?', ['🔵 Синий', '🟡 Жёлтый', '🟣 Фиолетовый'], 1, 'Банан жёлтый! Молодец!'),
        _PreschoolQuestion('Какая фигура?', ['🔵 Круг', '🟦 Квадрат', '🔺 Треугольник'], 0, 'Это круг! Отлично!'),
        _PreschoolQuestion('Какого цвета яблоко?', ['🔴 Красный', '🟢 Зелёный', '🟡 Жёлтый'], 0, 'Яблоко красное! Молодец!'),
        _PreschoolQuestion('Какая фигура?', ['🔵 Круг', '🔺 Треугольник', '🔲 Квадрат'], 3, 'Это квадрат! Отлично!'),
      ],
    ),
    _PreschoolActivity(
      'Мир животных и звуки природы', 
      '🐾', 
      Color(0xFFDDF2F7),
      'Животные и их звуки!',
      [
        _PreschoolQuestion('Кто как мяукает?', ['🐶 Собака', '🐱 Кошка', '🐶 Пёс'], 1, 'Кошка мяукает! Мяу-мяу!'),
        _PreschoolQuestion('Кто гавкает?', ['🐱 Кошка', '🐶 Собака', '🐱 Кот'], 1, 'Собака гавкает! Гав-гав!'),
        _PreschoolQuestion('Кто где живёт?', ['🐟 Рыба в воде', '🦊 Лиса в лесу', '🐶 Собака в доме'], 0, 'Рыба живёт в воде! Отлично!'),
        _PreschoolQuestion('Кто как поёт?', ['🐸 Лягушка: Ква-ква', '🐦 Птица: Чик-чирик', '🐶 Собака: Гав-гав'], 0, 'Лягушка поёт ква-ква!'),
      ],
    ),
    _PreschoolActivity(
      'Найди лишнее и Логика', 
      '🧩', 
      Color(0xFFF0E6FF),
      'Развиваем логическое мышление!',
      [
        _PreschoolQuestion('Что лишнее?', ['🍎 🍎 🍎', '🍌 🍌 🍌', '🥕 🥕'], 2, 'Морковь - овощ, а фрукты! Молодец!'),
        _PreschoolQuestion('Что лишнее?', ['🐶 🐶 🐶', '🐱 🐱 🐱', '🌳 🌳 🌳'], 2, 'Дерево - растение, а животные! Отлично!'),
        _PreschoolQuestion('Продолжи ряд: 🔵 🔴 🔵 ?', ['🔴 🔵 🔴', '🔵 🔵 🔵', '🔴 🔴 🔴'], 0, 'Молодец! Ритм сохраняется!'),
        _PreschoolQuestion('Продолжи ряд: 🍎 🍌 🍎 ?', ['🍌 🍎 🍌', '🍎 🍎 🍎', '🍌 🍌 🍌'], 0, 'Отлично! Ритм правильный!'),
      ],
    ),
    _PreschoolActivity(
      'Собери картинку (Мини-пазл 2×2)', 
      '🧩', 
      Color(0xFFFFF4E6),
      'Собери картинку из частей!',
      [
        _PreschoolQuestion('Собери котика!', ['🐱 🐱', '🐱 🐱', '🐱 🐱', '🐱 🐱'], 0, 'Молодец! Котик собран!'),
        _PreschoolQuestion('Собери машинку!', ['🚗 🚗', '🚗 🚗', '🚗 🚗', '🚗 🚗'], 0, 'Отлично! Машинка готова!'),
        _PreschoolQuestion('Собери домик!', ['🏠 🏠', '🏠 🏠', '🏠 🏠', '🏠 🏠'], 0, 'Молодец! Домик построен!'),
        _PreschoolQuestion('Собери цветок!', ['🌸 🌸', '🌸 🌸', '🌸 🌸', '🌸 🌸'], 0, 'Отлично! Цветок распустился!'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GameAppBar(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF87CEEB), // Небесно-голубой
              Color(0xFFE0F6FF), // Очень светлый голубой
              Color(0xFFB0E0E6), // Пале-голубой
            ],
          ),
        ),
        child: Column(
          children: [
            // Объёмная 3D-плашка сверху с маскотом и голосовой кнопкой
            Container(
              height: 120,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFE6F3FF), // Очень светлый голубой
                    Color(0xFFB3D9FF), // Светлый голубой
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.8),
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF4A90E2).withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.white,
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Маскот (Робот Z / Котёнок)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF9AD9FF),
                            Color(0xFF2B8CFF),
                            Color(0xFF0D5CE5),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF0D5CE5).withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/robot_z.png',
                          fit: BoxFit.contain,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Привет, юный исследователь!',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1E5A8E),
                            shadows: [
                              Shadow(
                                color: Colors.white,
                                offset: Offset(0, 1),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Давай играть и узнавать новое!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2E7BC6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              '⭐ Звёзды: $_stars',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFB17A00),
                              ),
                            ),
                            if (_showVoiceButton) ...[
                              const SizedBox(width: 16),
                              _VoiceButton(
                                onTap: () {
                                  VoiceManager.instance.speak(
                                    'Привет, юный исследователь! Давай играть и узнавать новое!'
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // 3D-кнопки возраста и режим "Я пока не читаю"
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Выбери возраст',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1E5A8E),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(_ages.length, (index) {
                      final isSelected = _age == index;
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: _AgeCapsuleButton(
                            age: _ages[index],
                            isSelected: isSelected,
                            onTap: () => setState(() {
                              _age = index;
                              if (index == 0) _pictureMode = true;
                            }),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  _PictureModeSwitch(
                    isOn: _pictureMode,
                    onChanged: (value) => setState(() {
                      _pictureMode = value;
                      _showVoiceButton = value;
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Сетка из 7 развивающих модулей
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: _activities.length,
                  itemBuilder: (context, index) {
                    final activity = _activities[index];
                    return _ActivityCard(
                      activity: activity,
                      pictureMode: _pictureMode,
                      onTap: () => _openActivity(activity, pictureMode: _pictureMode),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Новые 3D-экраны
            _newScreensSection(),
            const SizedBox(height: 20),
            // Подпись
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Короткие развивающие занятия с голосовыми подсказками. Занимайся вместе с ребёнком!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5A7A9A).withValues(alpha: 0.8),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Новые 3D-экраны
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Card3D(
                padding: const EdgeInsets.all(12),
                radius: 16,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFE6F3FF), Color(0xFFB3D9FF)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Новые 3D-экраны',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1E5A8E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => WritingScreen()),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🖊️ Волшебные прописи', style: TextStyle(color: Color(0xFF1E5A8E))),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => CountingScreen()),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🔢 Счёт до 10', style: TextStyle(color: Color(0xFF1E5A8E))),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => AlphabetScreen()),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🔤 Азбука и слоги', style: TextStyle(color: Color(0xFF1E5A8E))),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ColorsScreen()),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🎨 Цвета и фигуры', style: TextStyle(color: Color(0xFF1E5A8E))),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => LogicScreen()),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🧩 Логика', style: TextStyle(color: Color(0xFF1E5A8E))),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => PuzzlesScreen()),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🧩 Мини-пазлы', style: TextStyle(color: Color(0xFF1E5A8E))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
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

  static const _ages = ['2–3', '3–4', '4–5', '5–7 лет'];
  static const _activities = <_PreschoolActivity>[
    _PreschoolActivity(
      'Волшебные прописи', 
      '✏️', 
      Color(0xFFFFE7A8),
      'Научись писать буквы и цифры!',
      [
        _PreschoolQuestion('Какая буква?', ['А', 'О', 'М', 'С'], 0, 'Это буква А! Молодец!'),
        _PreschoolQuestion('Какая буква?', ['К', 'Л', 'М', 'Т'], 2, 'Это буква М! Отлично!'),
        _PreschoolQuestion('Какая цифра?', ['1', '2', '3', '4'], 0, 'Это цифра 1! Молодец!'),
        _PreschoolQuestion('Какая цифра?', ['3', '4', '5', '6'], 2, 'Это цифра 5! Отлично!'),
      ],
    ),
    _PreschoolActivity(
      'Весёлый счёт до 10', 
      '🔢', 
      Color(0xFFDDF4E5),
      'Считай предметы и числа!',
      [
        _PreschoolQuestion('Сколько яблок?', ['🍎 🍎', '🍎 🍎 🍎', '🍎 🍎 🍎 🍎'], 1, 'Три яблока! Молодец!'),
        _PreschoolQuestion('Сколько звёзд?', ['⭐ ⭐', '⭐ ⭐ ⭐ ⭐', '⭐'], 1, 'Четыре звезды! Отлично!'),
        _PreschoolQuestion('Сколько ракет?', ['🚀', '🚀 🚀', '🚀 🚀 🚀'], 2, 'Три ракеты! Молодец!'),
        _PreschoolQuestion('Сколько шаров?', ['🔴 🔴 🔴', '🔵 🔵', '🔴 🔴 🔴 🔴'], 0, 'Три красных шара! Отлично!'),
      ],
    ),
    _PreschoolActivity(
      'Говорящая Азбука и Слоги', 
      '🔤', 
      Color(0xFFE9DFFF),
      'Буквы, звуки и первые слова!',
      [
        _PreschoolQuestion('Какая буква?', ['А 🍉', 'О 🚗', 'И 🌸'], 0, 'Это буква А! А-а-а-апельсин!'),
        _PreschoolQuestion('Какая буква?', ['М 🐻', 'К 🚒', 'Т 🌈'], 0, 'Это буква М! М-м-м-медведь!'),
        _PreschoolQuestion('Какой слог?', ['МА-МА', 'ПА-ПА', 'ТА-ТА'], 0, 'МА-МА! Мамочка тебя любит!'),
        _PreschoolQuestion('Какой слог?', ['КОТ', 'ТОК', 'ОТК'], 0, 'КОТ! Котик говорит мяу!'),
      ],
    ),
    _PreschoolActivity(
      'Цвета и фигуры', 
      '🎨', 
      Color(0xFFFFE1E5),
      'Учим цвета и формы!',
      [
        _PreschoolQuestion('Какого цвета банан?', ['🔵 Синий', '🟡 Жёлтый', '🟣 Фиолетовый'], 1, 'Банан жёлтый! Молодец!'),
        _PreschoolQuestion('Какая фигура?', ['🔵 Круг', '🟦 Квадрат', '🔺 Треугольник'], 0, 'Это круг! Отлично!'),
        _PreschoolQuestion('Какого цвета яблоко?', ['🔴 Красный', '🟢 Зелёный', '🟡 Жёлтый'], 0, 'Яблоко красное! Молодец!'),
        _PreschoolQuestion('Какая фигура?', ['🔵 Круг', '🔺 Треугольник', '🔲 Квадрат'], 3, 'Это квадрат! Отлично!'),
      ],
    ),
    _PreschoolActivity(
      'Мир животных и звуки природы', 
      '🐾', 
      Color(0xFFDDF2F7),
      'Животные и их звуки!',
      [
        _PreschoolQuestion('Кто как мяукает?', ['🐶 Собака', '🐱 Кошка', '𐶊 Пёс'], 1, 'Кошка мяукает! Мяу-мяу!'),
        _PreschoolQuestion('Кто гавкает?', ['🐱 Кошка', '🐶 Собака', '🐱 Кот'], 1, 'Собака гавкает! Гав-гав!'),
        _PreschoolQuestion('Кто где живёт?', ['🐟 Рыба в воде', '🦊 Лиса в лесу', '🐶 Собака в доме'], 0, 'Рыба живёт в воде! Отлично!'),
        _PreschoolQuestion('Кто как поёт?', ['🐸 Лягушка: Ква-ква', '🐦 Птица: Чик-чирик', '🐶 Собака: Гав-гав'], 0, 'Лягушка поёт ква-ква!'),
      ],
    ),
    _PreschoolActivity(
      'Найди лишнее и Логика', 
      '🧩', 
      Color(0xFFF0E6FF),
      'Развиваем логическое мышление!',
      [
        _PreschoolQuestion('Что лишнее?', ['🍎 🍎 🍎', '🍌 🍌 🍌', '🥕 🥕'], 2, 'Морковь - овощ, а фрукты! Молодец!'),
        _PreschoolQuestion('Что лишнее?', ['🐶 🐶 🐶', '🐱 🐱 🐱', '🌳 🌳 🌳'], 2, 'Дерево - растение, а животные! Отлично!'),
        _PreschoolQuestion('Продолжи ряд: 🔵 🔴 🔵 ?', ['🔴 🔵 🔴', '🔵 🔵 🔵', '🔴 🔴 🔴'], 0, 'Молодец! Ритм сохраняется!'),
        _PreschoolQuestion('Продолжи ряд: 🍎 🍌 🍎 ?', ['🍌 🍎 🍌', '🍎 🍎 🍎', '🍌 🍌 🍌'], 0, 'Отлично! Ритм правильный!'),
      ],
    ),
    _PreschoolActivity(
      'Собери картинку (Мини-пазл 2×2)', 
      '🧩', 
      Color(0xFFFFF4E6),
      'Собери картинку из частей!',
      [
        _PreschoolQuestion('Собери котика!', ['🐱 🐱', '🐱 🐱', '🐱 🐱', '🐱 🐱'], 0, 'Молодец! Котик собран!'),
        _PreschoolQuestion('Собери машинку!', ['🚗 🚗', '🚗 🚗', '🚗 🚗', '🚗 🚗'], 0, 'Отлично! Машинка готова!'),
        _PreschoolQuestion('Собери домик!', ['🏠 🏠', '🏠 🏠', '🏠 🏠', '🏠 🏠'], 0, 'Молодец! Домик построен!'),
        _PreschoolQuestion('Собери цветок!', ['🌸 🌸', '🌸 🌸', '🌸 🌸', '🌸 🌸'], 0, 'Отлично! Цветок распустился!'),
      ],
    ),
  ];

  // Секция новых 3D-экранов
  Widget _newScreensSection() {
    return Card3D(
      padding: const EdgeInsets.all(16),
      radius: 20,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE6F3FF), Color(0xFFB3D9FF)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Новые 3D-экраны',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E5A8E),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _NewScreenButton(
                title: 'Волшебные прописи',
                emoji: '🖊️',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => WritingScreen()),
                  );
                },
                color: Color(0xFFE9DFFF),
              ),
              _NewScreenButton(
                title: 'Счёт до 10',
                emoji: '🔢',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CountingScreen()),
                  );
                },
                color: Color(0xFFDDF4E5),
              ),
              _NewScreenButton(
                title: 'Азбука и слоги',
                emoji: '🔤',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AlphabetScreen()),
                  );
                },
                color: Color(0xFFE9DFFF),
              ),
              _NewScreenButton(
                title: 'Цвета и фигуры',
                emoji: '🎨',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ColorsScreen()),
                  );
                },
                color: Color(0xFFDDF4E5),
              ),
              _NewScreenButton(
                title: 'Логика',
                emoji: '🧩',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => LogicScreen()),
                  );
                },
                color: Color(0xFFF0E6FF),
              ),
              _NewScreenButton(
                title: 'Мини-пазлы',
                emoji: '🧩',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PuzzlesScreen()),
                  );
                },
                color: Color(0xFFFFF4E6),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
                emoji: '🖊️',
                onTap: () {
                  // Навигация на writing_screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => WritingScreen()),
                  );
                },
                color: Color(0xFFE9DFFF),
              ),
              _NewScreenButton(
                title: 'Счёт до 10',
                emoji: '🔢',
                onTap: () {
                  // Навигация на counting_screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CountingScreen()),
                  );
                },
                color: Color(0xFFDDF4E5),
              ),
              _NewScreenButton(
                title: 'Азбука и слоги',
                emoji: '🔤',
                onTap: () {
                  // Навигация на alphabet_screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AlphabetScreen()),
                  );
                },
                color: Color(0xFFE9DFFF),
              ),
              _NewScreenButton(
                title: 'Цвета и фигуры',
                emoji: '🎨',
                onTap: () {
                  // Навигация на colors_screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ColorsScreen()),
                  );
                },
                color: Color(0xFFDDF4E5),
              ),
              _NewScreenButton(
                title: 'Логика',
                emoji: '🧩',
                onTap: () {
                  // Навигация на logic_screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => LogicScreen()),
                  );
                },
                color: Color(0xFFF0E6FF),
              ),
              _NewScreenButton(
                title: 'Мини-пазлы',
                emoji: '🧩',
                onTap: () {
                  // Навигация на puzzles_screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PuzzlesScreen()),
                  );
                },
                color: Color(0xFFFFF4E6),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NewScreenButton extends StatelessWidget {
  final String title;
  final String emoji;
  final VoidCallback onTap;
  final Color color;

  const _NewScreenButton({
    required this.title,
    required this.emoji,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withValues(alpha: 0.8)],
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF0D5CE5).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E5A8E),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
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
  const _PreschoolActivity(this.title, this.emoji, this.color, this.description, this.questions);
  final String title;
  final String emoji;
  final Color color;
  final String description;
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
  String _answerPicture(String answer) {
    const pictures = <String, String>{
      'А':'🦢', 'О':'🐙', 'У':'☂️', 'С':'🐘', 'М':'🐻', 'Т':'🐯',
      '1':'🍎', '2':'🍎🍎', '3':'🍎🍎🍎', '4':'🍎🍎🍎🍎', '5':'🍎🍎🍎🍎🍎',
      '6':'⭐⭐⭐⭐⭐⭐', '7':'⭐⭐⭐⭐⭐⭐⭐', '8':'⭐⭐⭐⭐⭐⭐⭐⭐', '9':'⭐⭐⭐⭐⭐⭐⭐⭐⭐', '10':'⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐',
      '🍎 🍎':'🍎🍎', '🍎 🍎 🍎':'🍎🍎🍎', '🍎 🍎 🍎 🍎':'🍎🍎🍎🍎',
      '⭐ ⭐':'⭐⭐', '⭐ ⭐ ⭐ ⭐':'⭐⭐⭐⭐', '🚀 🚀':'🚀🚀', '🚀 🚀 🚀':'🚀🚀🚀',
      'А 🍉':'🅰️🍉', 'М 🐻':'🅼️🐻',
      'МА-МА':'👩‍👧', 'ПА-ПА':'👨‍👧', 'КОТ':'🐱',
      '🔵 Круг':'🔵', '🟦 Квадрат':'🟦', '🔺 Треугольник':'🔺',
      '🔴 Красный':'🔴', '🟢 Зелёный':'🟢', '🟡 Жёлтый':'🟡',
      '🐱 Кошка':'🐱', '🐶 Собака':'🐶', '🐸 Лягушка: Ква-ква':'🐸',
      '🐦 Птица: Чик-чирик':'🐦', '🐶 Собака: Гав-гав':'🐶',
      '🐟 Рыба в воде':'🐟💧', '🦊 Лиса в лесу':'🦊🌲', '🐶 Собака в доме':'🐶🏠',
      '🐱 🐱':'🐱🐱', '🚗 🚗':'🚗🚗', '🏠 🏠':'🏠🏠', '🌸 🌸':'🌸🌸',
      '🔵 🔵':'🔵🔵', '🔵 🔴 🔵':'🔵🔴🔵', '🍎 🍌 🍎':'🍎🍌🍎',
    };
    return pictures[answer] ?? answer;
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
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Закрыть кнопку
            Row(
              children: [
                Text(widget.activity.emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.activity.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1E5A8E),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context, _correct == widget.activity.questions.length),
                  icon: const Icon(Icons.close, color: Color(0xFF2E7BC6)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Задание ${_questionIndex + 1} из ${widget.activity.questions.length}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2E7BC6).withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 16),
            // Вопрос с голосовой кнопкой
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.activity.color.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: widget.activity.color, width: 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      question.prompt,
                      style: TextStyle(
                        fontSize: widget.pictureMode ? 28 : 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1E5A8E),
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF9AD9FF),
                          Color(0xFF2B8CFF),
                          Color(0xFF0D5CE5),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF0D5CE5).withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.volume_up_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () => VoiceManager.instance.speak(question.prompt),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Варианты ответов
            ...List.generate(question.answers.length, (index) {
              final isSelected = _selected == index;
              final isCorrectAnswer = index == question.correctIndex;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _checked ? null : () => setState(() => _selected = index),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected 
                              ? (isCorrect ? Color(0xFF4CAF50) : Color(0xFFFF9800))
                              : Color(0xFFD6E0ED),
                          width: isSelected ? 3 : 2,
                        ),
                        gradient: isSelected
                            ? (isCorrect 
                                ? LinearGradient(colors: [Color(0xFFE8F5E8), Color(0xFFC8E6C9)])
                                : LinearGradient(colors: [Color(0xFFFFEBEE), Color(0xFFFFCDD2)]))
                            : null,
                        boxShadow: isSelected ? [
                          BoxShadow(
                            color: isCorrect 
                                ? Color(0xFF4CAF50).withValues(alpha: 0.3)
                                : Color(0xFFFF9800).withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ] : null,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected 
                                  ? (isCorrect ? Color(0xFF4CAF50) : Color(0xFFFF9800))
                                  : Color(0xFFE3F2FD),
                            ),
                            child: isSelected
                                ? Icon(
                                    isCorrect ? Icons.check_rounded : Icons.close_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  )
                                : Text(
                                    '${String.fromCharCode(65 + index)}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF1976D2),
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.pictureMode 
                                  ? _answerPicture(question.answers[index])
                                  : question.answers[index],
                              style: TextStyle(
                                fontSize: widget.pictureMode ? 24 : 16,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? (isCorrect ? Color(0xFF2E7D32) : Color(0xFFD84315))
                                    : Color(0xFF1E5A8E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            // Обратная связь и кнопка
            if (_checked) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isCorrect ? Color(0xFFE8F5E8) : Color(0xFFFFEBEE),
                  border: Border.all(
                    color: isCorrect ? Color(0xFF4CAF50) : Color(0xFFFF9800),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isCorrect ? Icons.emoji_events_rounded : Icons.lightbulb_rounded,
                      color: isCorrect ? Color(0xFF4CAF50) : Color(0xFFFF9800),
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${isCorrect ? 'Молодец! Верно! ⭐' : 'Попробуем ещё раз в следующий раз.'} ${question.explanation}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isCorrect ? Color(0xFF2E7D32) : Color(0xFFD84315),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Container(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _selected == null ? null : () {
                  if (!_checked) {
                    setState(() {
                      _checked = true;
                      if (isCorrect) _correct++;
                    });
                    // Звуковая обратная связь
                    if (isCorrect) {
                      HapticFeedback.lightImpact();
                    }
                  } else if (isLast) {
                    Navigator.pop(context, _correct == widget.activity.questions.length);
                  } else {
                    setState(() {
                      _questionIndex++;
                      _selected = null;
                      _checked = false;
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF2B8CFF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: Text(
                  !_checked ? 'Проверить' : isLast ? 'Завершить' : 'Дальше',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// Вспомогательные виджеты для 3D-стиля

class _AgeCapsuleButton extends StatelessWidget {
  final String age;
  final bool isSelected;
  final VoidCallback onTap;

  const _AgeCapsuleButton({
    required this.age,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.elasticOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF9AD9FF),
                    Color(0xFF2B8CFF),
                    Color(0xFF0D5CE5),
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.9),
                    Colors.white.withValues(alpha: 0.7),
                  ],
                ),
          border: Border.all(
            color: isSelected ? Colors.white : Color(0xFFD6E0ED),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: Color(0xFF0D5CE5).withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ] : [
            BoxShadow(
              color: Color(0xFFD6E0ED).withValues(alpha: 0.5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Center(
            child: Text(
              age,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: isSelected ? Colors.white : Color(0xFF1E5A8E),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VoiceButton extends StatelessWidget {
  final VoidCallback onTap;

  const _VoiceButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF9AD9FF),
              Color(0xFF2B8CFF),
              Color(0xFF0D5CE5),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF0D5CE5).withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.volume_up_rounded,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }
}

class _PictureModeSwitch extends StatelessWidget {
  final bool isOn;
  final ValueChanged<bool> onChanged;

  const _PictureModeSwitch({
    required this.isOn,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFE7A8),
            Color(0xFFFFD54F),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFFF9800).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: Color(0xFFFF9800), width: 2),
            ),
            child: Icon(
              isOn ? Icons.check_rounded : Icons.close_rounded,
              color: isOn ? Color(0xFFFF9800) : Color(0xFF9E9E9E),
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Я пока не читаю',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFE65100),
                  ),
                ),
                Text(
                  'Картинки и голосовые подсказки',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFBF360C),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => onChanged(!isOn),
            child: Container(
              width: 48,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: isOn ? Color(0xFFFF9800) : Color(0xFFE0E0E0),
                boxShadow: [
                  BoxShadow(
                    color: isOn ? Color(0xFFFF9800).withValues(alpha: 0.4) : Color(0xFFBDBDBD),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AnimatedAlign(
                alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final _PreschoolActivity activity;
  final bool pictureMode;
  final VoidCallback onTap;

  const _ActivityCard({
    required this.activity,
    required this.pictureMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.all(16),
      radius: 20,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          activity.color,
          activity.color.withValues(alpha: 0.8),
        ],
      ),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.9),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                activity.emoji,
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1E5A8E),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  activity.description,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E7BC6).withValues(alpha: 0.8),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF9AD9FF),
                  Color(0xFF2B8CFF),
                  Color(0xFF0D5CE5),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF0D5CE5).withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.play_arrow_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}
