import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';

class PuzzlesScreen extends StatefulWidget {
  const PuzzlesScreen({super.key});

  @override
  State<PuzzlesScreen> createState() => _PuzzlesScreenState;
}

class _PuzzlesScreenState extends State<PuzzlesScreen> {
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
        title: const Text('Собери картинку (Мини-пазл 2×2)'),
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
                    borderRadius: BorderCutomRadius(20),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),

            // Мини-пазлы
            _PuzzleCard(
              title: 'Котик',
              emoji: '🐱',
              color: Color(0xFFFFE1E5),
              description: 'Собери картиночку из частей',
              pieces: [
                {'part': 'Уши', 'position': 'верх'},
                {'part': 'Глаза', 'position': 'лицо'},
                {'part': 'Нос', 'position': 'лицо'},
                {'part': 'Хвостик', 'position': 'снизу'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Задание: собери котика из частей. Найди уши сначала!',
              ),
            ),
            const SizedBox(height: 12),
            _PuzzleCard(
              title: 'Машинка',
              emoji: '🚗',
              color: Color(0xFFFFF4E6),
              description: 'Собери машинку из деталей',
              pieces: [
                {'part': 'Колеса', 'position': 'низ'},
                {'part': 'Тело', 'position': 'центр'},
                {'part': 'Голова', 'position': 'верх'},
                {'part': 'Дверцы', 'position': 'бок'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Задание: собери машинку из частей. Найди колеса сначала!',
              ),
            ),
            const SizedBox(height: 12),
            _PuzzleCard(
              title: 'Домик',
              emoji: '🏠',
              color: Color(0xFFE0F7FA),
              description: 'Собери домик из частей',
              pieces: [
                {'part': 'Стены', 'position': 'центр'},
                {'part': 'Крыша', 'position': 'верх'},
                {'part': 'Окно', 'position': 'лево'},
                {'part': 'Дверь', 'position': 'право'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Задание: собери домик из частей. Найди крышу сначала!',
              ),
            ),
            const SizedBox(height: 12),
            _PuzzleCard(
              title: 'Цветок',
              emoji: '🌸',
              color: Color(0xFFFFF4E6),
              description: 'Собери цветок из pétales',
              pieces: [
                {'part': 'Пétal 1', 'position': 'верх'},
                {'part': 'Пétal 2', 'position': 'право'},
                {'part': 'Пétal 3', 'position': 'низ'},
                {'part': 'Пétal 4', 'position': 'лево'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Задание: собери цветок из pétал. Найди первый pétal!',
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
                      'У вас $_stars звёзд. Отлично собрал мини-пазлы!',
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

class _PuzzleCard extends StatelessWidget {
  final String title;
  final String emoji;
  final Color color;
  final String description;
  final List<Map<String, dynamic>> pieces;
  final VoidCallback onVoice;

  const _PuzzleCard({
    required this.title,
    required this.emoji,
    required this.color,
    required this.description,
    required this.pieces,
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
          ...List.generate(pieces.length, (index) {
            final piece = pieces[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      piece['part'],
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF2E7BC6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, color: Color(0xFF6E8BAB), size: 16),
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