import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';

class AlphabetScreen extends StatefulWidget {
  const AlphabetScreen({super.key});

  @override
  State<AlphabetScreen> createState() => _AlphabetScreenState;
}

class _AlphabetScreenState extends State<AlphabetScreen> {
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
        title: const Text('Говорящая Азбука и Слоги'),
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

            // Буквы и слогі
            _AlphabetCard(
              title: 'Буквы алфавита',
              emoji: '🔤',
              color: Color(0xFFE9DFFF),
              description: 'Учим буквы и звуки',
              letters: [
                {'letter': 'А', 'word': 'Апельсин', 'sound': 'А-а-а-апельсин!'},
                {'letter': 'Б', 'word': 'Банан', 'sound': 'Б-б-б-банан!'},
                {'letter': 'В', 'word': 'Волк', 'sound': 'Ввв-волк!'},
                {'letter': 'Г', 'word': 'Гусь', 'sound': 'Ггг-гусь!'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Азбука русского алфавита. Буква А говорит: А-а-а-апельсин!',
              ),
            ),
            const SizedBox(height: 12),
            _AlphabetCard(
              title: 'Слогов 결합',
              emoji: '🎵',
              color: Color(0xFFFFF4E6),
              description: 'Складываем слоги в слоги',
              syllables: [
                {'syllable': 'МА', 'word': 'МАМА'},
                {'syllable': 'ПА', 'word': 'ПАПА'},
                {'syllable': 'ТА', 'word': 'ТАТА'},
                {'syllable': 'КО', 'word': 'КОТ'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Слог Ма. Мама тебя любит!',
              ),
            ),
            const SizedBox(height: 12),
            _AlphabetCard(
              title: 'Первые слова',
              emoji: '📚',
              color: Color(0xFFDDF4E5),
              description: 'Слова из изученных букв',
              words: [
                {'word': 'МАМА'},
                {'word': 'ПАПА'},
                {'word': 'КОТ'},
                {'word': 'РАК'},
              ],
              onVoice: () => VoiceManager.instance.speak(
                'Первые слова: мама, папа, кот.',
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
                      'У вас $_stars звёзд. Отлично знаешь алфавит!',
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

class _AlphabetCard extends StatelessWidget {
  final String title;
  final String emoji;
  final Color color;
  final String description;
  final List<Map<String, dynamic>> letters;
  final List<Map<String, dynamic>> syllables;
  final List<Map<String, dynamic>> words;
  final VoidCallback onVoice;

  const _AlphabetCard({
    required this.title,
    required this.emoji,
    required this.color,
    required this.description,
    required this.letters,
    required this.syllables,
    required this.words,
    required this.onVoice,
  });

  @override
  Widget build(BuildContext context) {
    // Determine which list to show based on card type
    final items = title.contains('Буквы') ? letters :
                  title.contains('Слогов') ? syllables : words;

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
                      item['letter'] ?? item['syllable'] ?? item['word'],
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