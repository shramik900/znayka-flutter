import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';

class ColorsScreen extends StatefulWidget {
  const ColorsScreen({super.key});

  @override
  State<ColorsScreen> createState() => _ColorsScreenState;
}

class _ColorsScreenState extends State<ColorsScreen> {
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
        title: const Text('Цвета и фигуры'),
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

            // Цвета
            _ColorCard(
              title: 'Основные цвета',
              emoji: '🎨',
              color: Color(0xFFE9DFFF),
              description: 'Учим цвета повседневных объектов',
              colors: [
                {'name': 'Красный', 'objects': ['яблоко', 'машина', 'роза'], 'voice': 'Красный цвет!'},
                {'name': 'Синий', 'objects': ['небо', 'ボール', 'морская волна'], 'voice': 'Синий цвет!'},
                {'name': 'Желтый', 'objects': ['банан', 'солнце', 'груша'], 'voice': 'Желтый цвет!'},
                {'name': 'Зелёный', 'objects': [' Трава', 'дерево', 'лист'], 'voice': 'Зелёный цвет!'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Урок цветов. Основные цвета: красный, синий, жёлтый и зелёный.',
              ),
            ),
            const SizedBox(height: 12),
            _ColorCard(
              title: 'Смешивание цветов',
              emoji: '🎨',
              color: Color(0xFFFFF4E6),
              description: 'Получаем новые цвета',
              colorPairs: [
                {'color1': 'Красный', 'color2': 'Синий', 'result': 'Фиолетовый'},
                {'color1': 'Синий', 'color2': 'Желтый', 'result': 'Зелёный'},
                {'color1': 'Красный', 'color2': 'Желтый', 'result': 'Оранжевый'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Смешиваем красный и синий - получается фиолетовый цвет.',
              ),
            ),
            const SizedBox(height: 12),
            _ColorCard(
              title: 'Фигуры и цвета',
              emoji: '📐',
              color: Color(0xFFDDF4E5),
              description: 'Цвета геометрических фигур',
              shapes: [
                {'shape': 'Круг', 'color': 'Красный'},
                {'shape': 'Квадрат', 'color': 'Синий'},
                {'shape': 'Треугольник', 'color': 'Зелёный'},
                {'shape': 'Ромб', 'color': 'Желтый'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Красный круг. Какой цвет у квадрата?',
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
                      'У вас $_stars звёзд. Отлично знаешь цвета!',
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

class _ColorCard extends StatelessWidget {
  final String title;
  final String emoji;
  final Color color;
  final String description;
  final List<Map<String, dynamic>> colors;
  final List<Map<String, dynamic>> colorPairs;
  final List<Map<String, dynamic>> shapes;
  final VoidCallback onVoice;

  const _ColorCard({
    required this.title,
    required this.emoji,
    required this.color,
    required this.description,
    required this.colors,
    required this.colorPairs,
    required this.shapes,
    required this.onVoice,
  });

  @override
  Widget build(BuildContext context) {
    // Determine which list to show based on card type
    final items = title.contains('Основные') ? colors :
                  title.contains('Смешивание') ? colorPairs : shapes;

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
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item['name'] ?? item['color1'] ?? item['shape'] ?? '',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E5A8E),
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