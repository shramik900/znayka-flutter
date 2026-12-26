import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';

class LogicScreen extends StatefulWidget {
  const LogicScreen({super.key});

  @override
  State<LogicScreen> createState() => _LogicScreenState;
}

class _LogicScreenState extends State<LogicScreen> {
  int _selectedAgeIndex = 0;
  static const _ages = ['2–3', '3–4', '4–5', '5–7 лет'];
  int _stars = 0;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Найди лишнее и Логика'),
        backgroundColor: Color(0xFF2B8CFF),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Возрастной селектор
            Text(
              'Выбери возраст',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1E5A8E),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: List.generate(_ages.length, (index) {
                final isSelected = _selectedAgeIndex == index;
                return FilterChip(
                  label: Text(
                    _ages[index],
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : Color(0xFF1E5A8E),
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: Color(0xFF9AD9FF),
                  checkColor: Colors.white,
                  onSelected: (selected) => setState(() => _selectedAgeIndex = index),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),

            // Логические задания
            _LogicCard(
              title: 'Что лишнее?',
              emoji: '🧩',
              color: Color(0xFFF0E6FF),
              description: 'Развиваем логическое мышление',
              tasks: [
                {'prompt': 'Что лишнее?', 'items': ['🍎 🍎 🍌', '🍌 🍌 🍌', '🥕 🥕'], 'correctIndex': 2, 'explanation': 'Морковь - овощ, а фрукты!'},
                {'prompt': 'Что лишнее?', 'items': ['🐶 🐶 🐱', '🐱 🐱 🐱', '🌳 🌳 🌳'], 'correctIndex': 2, 'explanation': 'Дерево - растение, а животные!'},
                {'prompt': 'Продолжи ряд:', 'items': ['🔵 🔴 🔵 ?', '🔴 🔵 🔵', '🔵 🔵 🔵'], 'correctIndex': 0, 'explanation': 'Ритм сохраняется!'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Задание: найди лишний предмет. Внимательно посмотри на картинки.',
              ),
            ),
            const SizedBox(height: 12),
            _LogicCard(
              title: 'Паттерны и серии',
              emoji: '⚡',
              color: Color(0xFFFFF4E6),
              description: 'Продолжи паттерн',
              tasks: [
                {'prompt': 'Продолжи ряд:', 'items': ['🔵 🔴 🔵 ?', '🔴 🔵 🔵', '🔵 🔵 🔵'], 'correctIndex': 0, 'explanation': 'Молодец! Ритм сохраняется!'},
                {'prompt': 'Продолжи ряд:', 'items': ['🍎 🍌 🍎 ?', '🍌 🍎 🍌', '🍎 🍎 🍌'], 'correctIndex': 0, 'explanation': 'Отлично! Ритм правильный!'},
                {'prompt': 'Тип ряда:', 'items': ['Цветной', 'Чередующийся', 'По возрастанию'], 'correctIndex': 1, 'explanation': 'Чередующийся ряд меняет цвета'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Задание: продолжи ряд фигур. Обрати внимание на порядок.',
              ),
            ),
            const SizedBox(height: 12),
            _LogicCard(
              title: 'Сравнение и классификация',
              emoji: '📊',
              color: Color(0xFFDDF4E5),
              description: 'Сравни и классифицируй объекты',
              tasks: [
                {'prompt': 'Что объединяет: ', 'items': ['Собака и кошка', 'Яблоко и морковь', 'Дом и дерево'], 'correctIndex': 0, 'explanation': 'Домашние питомцы!'},
                {'prompt': 'Где живет: ', 'items': ['Рыба:', 'Корова:', 'Лось?'], 'correctIndex': 0, 'explanation': 'Рыба в воде.'},
                {'prompt': 'Какое лишнее: ', 'items': ['🌞 ☔ 🍄', '🍎 🍌 🥕'], 'correctIndex': 1, 'explanation': 'Морковь - овощ, остальное - фрукты и ягоды!'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Задание: сравни объекты и найди общее или лишнее. Внимательно смотри!',
              ),
            ),
            const SizedBox(height: 24),

            // Статистика
            Card3D(
              padding: const EdgeInsets.all(16),
              radius: 16,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE6F3FF), Color(0xFFB3D9FF)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Звёзды: $_stars',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E5A8E),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.volume_up_rounded, color: Color(0xFF0D5CE5)),
                    onPressed: () => VoiceManager.instance.speak(
                      'У вас $_stars звёзд. Отличная работа с логикой!',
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

class _LogicCard extends StatelessWidget {
  final String title;
  final String emoji;
  final Color color;
  final String description;
  final List<Map<String, dynamic>> tasks;
  final VoidCallback onVoice;

  const _LogicCard({
    required this.title,
    required this.emoji,
    required this.color,
    required this.description,
    required this.tasks,
    required this.onVoice,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.all(20),
      radius: 20,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color, color.withValues(alpha: 0.8)],
      ),
      onTap: onVoice,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                emoji,
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1E5A8E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2E7BC6).withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(tasks.length, (index) {
            final task = tasks[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task['prompt'],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E5A8E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...List.generate(task['items'].length, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        task['items'][i],
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF2E7BC6),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
          const Spacer(),
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF9AD9FF), Color(0xFF2B8CFF)],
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
                    size: 16,
                  ),
                  onPressed: onVoice,
                ),
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_rounded, color: Color(0xFF6E8BAB), size: 20),
            ],
          ),
        ],
      ),
    );
  }
}