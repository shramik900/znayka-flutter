import 'package:flutter/material.dart';
import '../../widgets/pixar_sky_background.dart';
import '../../core/services/voice_manager.dart';
import '../../core/services/save_manager.dart';
import 'writing_screen.dart';
import 'counting_screen.dart';
import 'alphabet_screen.dart';
import 'colors_screen.dart';
import 'logic_screen.dart';
import 'puzzles_screen.dart';
import 'music_screen.dart';
import 'animals_screen.dart';

class PreschoolScreen extends StatefulWidget {
  const PreschoolScreen({super.key});

  @override
  State<PreschoolScreen> createState() => _PreschoolScreenState();
}

class _PreschoolScreenState extends State<PreschoolScreen> {
  int _age = 1;
  int _stars = 0;
  bool _showVoiceButton = true;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
  }

  static final _ages = ['2–3 года', '3–4 года', '4–5 лет', '5–7 лет'];
  static final _activities = <_Activity>[
    _Activity(
      'Волшебные прописи',
      '✏️',
      Color(0xFFFFE7A8),
      'Научись писать буквы и цифры!',
      () => WritingScreen(),
    ),
    _Activity(
      'Весёлый счёт до 10',
      '🔢',
      Color(0xFFDDF4E5),
      'Считай предметы и числа!',
      () => CountingScreen(),
      'preschool-Весёлый счёт до 10',
    ),
    _Activity(
      'Буквы и звуки',
      '🔤',
      Color(0xFFE9DFFF),
      'Буквы, звуки и первые слова!',
      () => AlphabetScreen(),
      'preschool-Буквы и звуки',
    ),
    _Activity(
      'Цвета и фигуры',
      '🎨',
      Color(0xFFFFE1E5),
      'Учим цвета и формы!',
      () => ColorsScreen(),
      'preschool-Цвета и фигуры',
    ),
    _Activity(
      'Мама и малыш',
      '🐾',
      Color(0xFFE8F5E8),
      'Кто как говорит, чей домик!',
      () => AnimalsScreen(),
      'preschool-Мама и малыш',
    ),
    _Activity(
      'Волшебное пианино',
      '🎵',
      Color(0xFFFFE8F0),
      'Клавиши радуги и звуки зверят!',
      () => const PreschoolMusicScreen(),
    ),
    _Activity(
      'Логика: Найди лишнее',
      '🧩',
      Color(0xFFF0E6FF),
      'Визуальные задачки на смекалку!',
      () => LogicScreen(),
    ),
    _Activity(
      'Собери картинку (Пазл)',
      '🧩',
      Color(0xFFFFF4E6),
      'Собери яркую картинку из частей!',
      () => PuzzlesScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Знайка Малыш'),
        backgroundColor: Color(0xFFFF6B6B),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: PixarSkyBackground(
        child: Column(
          children: [
            // 3D-баннер с анимацией, счётчиком звёзд и кнопками
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFF6B6B),
                    Color(0xFF4ECDC4),
                    Color(0xFF45B7D1),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.9),
                  width: 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF45B7D1).withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.white,
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Анимированный фон
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: 1.0,
                          colors: [
                            Colors.white.withValues(alpha: 0.3),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Основное содержимое
                  Row(
                    children: [
                      // Левая часть: маскот и звёзды
                      Expanded(
                        flex: 3,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Пульсирующий маскот
                              AnimatedContainer(
                                duration: Duration(milliseconds: 1500),
                                curve: Curves.easeInOut,
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.white,
                                        Colors.white.withValues(alpha: 0.8),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.2),
                                        blurRadius: 15,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: Image.asset(
                                      'assets/images/robot_mascot_clean.png',
                                      fit: BoxFit.contain,
                                      color: Color(0xFFFF6B6B),
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: 60,
                                          height: 60,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Color(0xFFFF6B6B),
                                                Color(0xFF4ECDC4),
                                              ],
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.emoji_emotions_rounded,
                                            color: Colors.white,
                                            size: 30,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Счётчик звёзд
                              Container(
                                key: const ValueKey('preschool-stars'),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      color: Color(0xFFFFB300),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$_stars',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF2E7D32),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Правая часть: кнопки
                      Expanded(
                        flex: 2,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Кнопка "Мой Альбом Наклеек"
                            Container(
                              height: 40,
                              child: ElevatedButton(
                                onPressed: () => _showStickerAlbum(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFFFFD93D),
                                  foregroundColor: Color(0xFF2E7D32),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  elevation: 4,
                                  shadowColor: Color(0xFF2E7D32).withValues(alpha: 0.3),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.photo_album_rounded,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Альбом',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Голосовая кнопка
                            GestureDetector(
                              onTap: () {
                                VoiceManager.instance.speak('Привет, малыш! Выбери игру!');
                              },
                              child: Container(
                                width: 60,
                                height: 60,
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
                                      blurRadius: 15,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.volume_up_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Переключатель озвучки
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.record_voice_over_rounded,
                    color: Color(0xFF45B7D1),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Я пока не читаю',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF45B7D1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Switch(
                    value: _showVoiceButton,
                    onChanged: (value) => setState(() => _showVoiceButton = value),
                    activeColor: Color(0xFF45B7D1),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Ряд выбора возраста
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
                          child: GestureDetector(
                            onTap: () => setState(() => _age = index),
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
                                          Color(0xFFFF6B6B),
                                          Color(0xFF4ECDC4),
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
                                    color: Color(0xFF45B7D1).withValues(alpha: 0.4),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ] : null,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: Text(
                                    _ages[index],
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected ? Colors.white : Color(0xFF1E5A8E),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Сетка из 8 крупных сочных 3D-карточек
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: _activities.length,
                  itemBuilder: (context, index) {
                    final activity = _activities[index];
                    return GestureDetector(
                      key: ValueKey('preschool-${activity.title}'),
                      onTap: () {
                        VoiceManager.instance.speak('Открываю ${activity.title}');
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => activity.screenBuilder()),
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.elasticOut,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [activity.color, activity.color.withValues(alpha: 0.8)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF45B7D1).withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: Colors.white,
                              blurRadius: 8,
                              offset: const Offset(0, -3),
                            ),
                          ],
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.8),
                            width: 3,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // 3D-иконка
                            Container(
                              width: 80,
                              height: 80,
                              margin: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white,
                                    Colors.white.withValues(alpha: 0.8),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Text(
                                activity.emoji,
                                style: TextStyle(fontSize: 40),
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Заголовок
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  activity.title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF1E5A8E),
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            // Описание
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(17),
                                  bottomRight: Radius.circular(17),
                                ),
                              ),
                              child: Text(
                                activity.description,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E5A8E).withValues(alpha: 0.9),
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
  
  void _showStickerAlbum(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Шапка альбома
            Container(
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFF6B6B),
                    Color(0xFF4ECDC4),
                  ],
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 20),
                  Icon(
                    Icons.photo_album_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Мой Альбом Наклеек',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 20),
                ],
              ),
            ),
            
            // Сетка наклеек
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: 8,
                  itemBuilder: (context, index) {
                    final stickers = [
                      'sticker_dino.png',
                      'sticker_rocket.png',
                      'sticker_unicorn.png',
                      'sticker_robot.png',
                      'sticker_star.png',
                      'sticker_heart.png',
                      'sticker_sun.png',
                      'sticker_moon.png',
                    ];
                    
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFFFE8E8),
                            Color(0xFFE8F5E8),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFFF6B6B),
                                  Color(0xFF4ECDC4),
                                ],
                              ),
                            ),
                            child: Icon(
                              Icons.star_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Наклейка ${index + 1}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E5A8E),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Activity {
  const _Activity(this.title, this.emoji, this.color, this.description, this.screenBuilder, [this.keyName]);
  final String title;
  final String emoji;
  final Color color;
  final String description;
  final Widget Function() screenBuilder;
  final String? keyName;
}