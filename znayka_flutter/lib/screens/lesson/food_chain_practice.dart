import 'package:flutter/material.dart';
import '../../core/widgets/clay_button.dart';

/// A short, touch-friendly exercise for assembling a valid food chain.
class FoodChainPractice extends StatefulWidget {
  const FoodChainPractice({super.key});

  @override
  State<FoodChainPractice> createState() => _FoodChainPracticeState();
}

class _FoodChainPracticeState extends State<FoodChainPractice> {
  static const _organisms = ['Трава', 'Мышь', 'Сова', 'Олень', 'Волк'];
  static const _validChains = [
    ['Трава', 'Мышь', 'Сова'],
    ['Трава', 'Олень', 'Волк'],
  ];

  final List<String> _chain = [];
  bool? _isCorrect;

  void _add(String organism) {
    if (_chain.length == 3 || _chain.contains(organism)) return;
    setState(() {
      _chain.add(organism);
      _isCorrect = null;
    });
  }

  void _check() {
    if (_chain.length != 3) return;
    setState(() {
      _isCorrect = _validChains.any((answer) =>
          answer.asMap().entries.every((entry) => _chain[entry.key] == entry.value));
    });
  }

  void _reset() {
    setState(() {
      _chain.clear();
      _isCorrect = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const ValueKey('food-chain-practice'),
      color: const Color(0xFFF1F7FF),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Собери пищевую цепь',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            const Text('Нажимай на организмы в порядке передачи пищи: от того, кого едят, к тому, кто ест.'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(3, (index) {
                final value = index < _chain.length ? _chain[index] : 'Звено ${index + 1}';
                return Container(
                  constraints: const BoxConstraints(minWidth: 88),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF8AB8F8)),
                  ),
                  child: Text(value, textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                );
              }),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _organisms.map((organism) {
                final used = _chain.contains(organism);
                return ClayButton(
                  color: used ? const Color(0xFFD7E9FF) : const Color(0xFFF1F6FD),
                  foregroundColor: const Color(0xFF203B60),
                  borderRadius: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  onPressed: used ? null : () => _add(organism),
                  child: Text(organism),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ClayButton(
                  key: const ValueKey('food-chain-check'),
                  onPressed: _chain.length == 3 ? _check : null,
                  child: const Text('Проверить цепь'),
                ),
                ClayButton(
                  key: const ValueKey('food-chain-reset'),
                  onPressed: _reset,
                  child: const Text('Начать заново'),
                ),
              ],
            ),
            if (_isCorrect == true)
              const Text('Верно! Пища и энергия передаются по цепи в правильном направлении.',
                  key: ValueKey('food-chain-correct'),
                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.w800))
            else if (_isCorrect == false)
              const Text('Пока неверно. Начни с растения, затем выбери животное, которое им питается.',
                  key: ValueKey('food-chain-incorrect'),
                  style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
