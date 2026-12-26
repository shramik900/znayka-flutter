import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';

class WritingScreen extends StatefulWidget {
  const WritingScreen({super.key});

  @override
  State<WritingScreen> createState() => _WritingScreenState();
}

class _WritingScreenState extends State<WritingScreen> {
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
        title: const Text('Волшебные прописи'),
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

            // Метод прописи
            _MethodCard(
              title: 'Буквы',
              emoji: '🔤',
              color: Color(0xFFE9DFFF),
              description: 'Учим писать буквы русского алфавита',
              onVoice: () => VoiceManager.instance.speak(
                'Урок по написанию букв. Начинаем с буквы А.',
              ),
              onTap: () {
                // Начать занятие по написанию букв
              },
            ),
            const SizedBox(height: 12),
            _MethodCard(
              title: 'Цифры',
              emoji: '🔢',
              color: Color(0xFFDDF4E5),
              description: 'Учим писать цифры и примины',
              onVoice: () => VoiceManager.instance.speak(
                'Урок по написанию цифр. Начинаем с цифры 1.',
              ),
              onTap: () {
                // Начать занятие по написанию цифр
              },
            ),
            const SizedBox(height: 12),
            _MethodCard(
              title: 'Слова',
              emoji: '📝',
              color: Color(0xFFFFF4E6),
              description: 'Учим писать первые слова',
              onVoice: () => VoiceManager.instance.speak(
                'Урок по написанию слов. Первое слово — мама.',
              ),
              onTap: () {
                // Начать занятие по написанию слов
              },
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
                      'У вас $_stars звёзд. Продолжай в том же духе!',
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

class _MethodCard extends StatelessWidget {
  final String title;
  final String emoji;
  final Color color;
  final String description;
  final VoidCallback onVoice;
  final VoidCallback onTap;

  const _MethodCard({
    required this.title,
    required this.emoji,
    required this.color,
    required this.description,
    required this.onVoice,
    required this.onTap,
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
      onTap: onTap,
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