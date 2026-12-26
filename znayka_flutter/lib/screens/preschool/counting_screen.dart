import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';

class CountingScreen extends StatefulWidget {
  const CountingScreen({super.key});

  @override
  State<CountingScreen> createState() => _CountingScreenState;
}

class _CountingScreenState extends State<CountingScreen> {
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
        title: const Text('Весёлый счёт до 10'),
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

            // Задачи на счет
            _CountingCard(
              title: 'Предметы до 5',
              emoji: '🍎',
              color: Color(0xFFDDF4E5),
              description: 'Считай предметы и выбери правильный ответ',
              items: [
                {'question': 'Сколько яблок?', 'answers': ['2', '3', '4', '5'], 'correct': 1},
                {'question': 'Сколько роз?', 'answers': ['1', '2', '3', '4'], 'correct': 0},
                {'question': 'Сколько машинок?', 'answers': ['3', '4', '5', '6'], 'correct': 2},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Счёт до десяти. Считаем предметы вокруг нас.',
              ),
            ),
            const SizedBox(height: 12),
            _CountingCard(
              title: 'Цифры до 10',
              emoji: '🔢',
              color: Color(0xFFE9DFFF),
              description: 'Соответствие цифр количеству',
              items: [
                {'question': 'Какая цифра показывает 4 предмета?', 'answers': ['2', '3', '4', '5'], 'correct': 2},
                {'question': 'Какая цифра показывает 1 предмет?', 'answers': ['1', '2', '3', '4'], 'correct': 0},
                {'question': 'Какая цифра показывает 7 предметов?', 'answers': ['5', '6', '7', '8'], 'correct': 1},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Цифры от одного до десяти. Какой цифра нам нужна?',
              ),
            ),
            const SizedBox(height: 12),
            _CountingCard(
              title: 'Сумма чисел',
              emoji: '➕',
              color: Color(0xFFFFF4E6),
              description: 'Простое сложение в пределах 10',
              items: [
                {'question': '1 + 2 = ?', 'answers': ['2', '3', '4', '5'], 'correct': 1},
                {'question': '2 + 3 = ?', 'answers': ['4', '5', '6', '7'], 'correct': 0},
                {'question': '3 + 1 = ?', 'answers': ['3', '4', '5', '6'], 'correct': 0},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Сложение: одно и двое будут три.',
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
                      'У вас $_stars звёзд. Отличная работа с числами!',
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

class _CountingCard extends StatelessWidget {
  final String title;
  final String emoji;
  final Color color;
  final String description;
  final List<Map<String, dynamic>> items;
  final VoidCallback onVoice;

  const _CountingCard({
    required this.title,
    required this.emoji,
    required this.color,
    required this.description,
    required this.items,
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
          ...List.generate(items.length, (index) {
            final item = items[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(
                  item['question'],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E5A8E),
                  ),
                ),
                trailing: DropdownButton<String>(
                  value: item['answers'][item['correct']],
                  onChanged: (_) {},
                  items: item['answers'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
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