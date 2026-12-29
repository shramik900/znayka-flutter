import 'package:flutter/material.dart';
import '../../widgets/pixar_sky_background.dart';
import '../../core/services/voice_manager.dart';

class AnimalsScreen extends StatefulWidget {
  const AnimalsScreen({super.key});

  @override
  State<AnimalsScreen> createState() => _AnimalsScreenState();
}

class _AnimalsScreenState extends State<AnimalsScreen> {
  int _currentCategory = 0;
  
  static final List<Map<String, dynamic>> _categories = [
    {
      'name': 'Домашние животные',
      'icon': '🏠',
      'animals': [
        {'name': 'Кошка', 'sound': 'мяу', 'emoji': '🐱', 'baby': 'Котёнок'},
        {'name': 'Собака', 'sound': 'гав-гав', 'emoji': '🐶', 'baby': 'Щенок'},
        {'name': 'Корова', 'sound': 'му-му', 'emoji': '🐄', 'baby': 'Телёнок'},
        {'name': 'Коза', 'sound': 'ме-ме', 'emoji': '🐐', 'baby': 'Козлёнок'},
      ],
    },
    {
      'name': 'Дикие животные',
      'icon': '🌲',
      'animals': [
        {'name': 'Лиса', 'sound': 'тяф-тяф', 'emoji': '🦊', 'baby': 'Лисичка'},
        {'name': 'Волк', 'sound': 'аууу', 'emoji': '🐺', 'baby': 'Волчонок'},
        {'name': 'Медведь', 'sound': 'ррр', 'emoji': '🐻', 'baby': 'Медвежонок'},
        {'name': 'Заяц', 'sound': 'фью-фью', 'emoji': '🐰', 'baby': 'Зайчонок'},
      ],
    },
    {
      'name': 'Птицы',
      'icon': '🦅',
      'animals': [
        {'name': 'Сова', 'sound': 'ух-ух', 'emoji': '🦉', 'baby': 'Совёнок'},
        {'name': 'Орел', 'sound': 'кии', 'emoji': '🦅', 'baby': 'Орлёнок'},
        {'name': 'Воробей', 'sound': 'чик-чирик', 'emoji': '🐦', 'baby': 'Воробьишко'},
        {'name': 'Пингвин', 'sound': 'кри-кри', 'emoji': '🐧', 'baby': 'Пингвинёнок'},
      ],
    },
    {
      'name': 'Животные Африки',
      'icon': '🦁',
      'animals': [
        {'name': 'Лев', 'sound': 'рррр', 'emoji': '🦁', 'baby': 'Львёнок'},
        {'name': 'Слон', 'sound': 'тру-тру', 'emoji': '🐘', 'baby': 'Слонёнок'},
        {'name': 'Жираф', 'sound': 'глух-глух', 'emoji': '🦒', 'baby': 'Жирафёнок'},
        {'name': 'Зебра', 'sound': 'и-и-и', 'emoji': '🦓', 'baby': 'Зебрёнок'},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Мама и малыш'),
        backgroundColor: Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: PixarSkyBackground(
        child: Column(
          children: [
            // Верхняя шапка
            Container(
              height: 100,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF4CAF50),
                    Color(0xFF2E7D32),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF2E7D32).withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      width: 60,
                      height: 60,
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
                      ),
                      child: Text(
                        '🐾',
                        style: TextStyle(fontSize: 32),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Мама и малыш',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Кто как говорит? Найди маму!',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      VoiceManager.instance.speak('Кто как говорит? Найди маму!');
                    },
                    child: Container(
                      width: 50,
                      height: 50,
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
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.volume_up_rounded,
                        color: Color(0xFF2E7D32),
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Категории животных
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_categories.length, (index) {
                    final category = _categories[index];
                    final isSelected = _currentCategory == index;
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() => _currentCategory = index);
                        VoiceManager.instance.speak(category['name']);
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: isSelected
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF4CAF50),
                                    Color(0xFF2E7D32),
                                  ],
                                )
                              : LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white,
                                    Colors.white.withValues(alpha: 0.8),
                                  ],
                                ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Color(0xFF2E7D32).withValues(alpha: 0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                          border: Border.all(
                            color: isSelected ? Colors.white : Color(0xFF4CAF50),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              category['icon'],
                              style: TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              category['name'],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: isSelected ? Colors.white : Color(0xFF2E7D32),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            
            // Сетка животных
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: _categories[_currentCategory]['animals'].length,
                  itemBuilder: (context, index) {
                    final animal = _categories[_currentCategory]['animals'][index];
                    
                    return GestureDetector(
                      onTap: () {
                        VoiceManager.instance.speak('${animal['name']} говорит ${animal['sound']}');
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFE8F5E8),
                              Color(0xFFC8E6C9),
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
                            Text(
                              animal['emoji'],
                              style: TextStyle(fontSize: 50),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              animal['name'],
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF2E7D32),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              animal['baby'],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF4CAF50),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Color(0xFF4CAF50).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                animal['sound'],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF2E7D32),
                                ),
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
            
            // Инструкция
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFF4CAF50).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF4CAF50), width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb_rounded,
                    color: Color(0xFF4CAF50),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Нажми на животное, чтобы услышать, как оно говорит!',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}