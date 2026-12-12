import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/clay_card.dart';

class MistakesScreen extends StatefulWidget {
  const MistakesScreen({super.key});

  @override
  State<MistakesScreen> createState() => _MistakesScreenState();
}

class _MistakesScreenState extends State<MistakesScreen> {
  @override
  Widget build(BuildContext context) {
    final items = SaveManager.instance.mistakes;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final padding = constraints.maxWidth >= 1100 ? 28.0 : 16.0;
        if (items.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(padding),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ClayCard(
                  color: Colors.white,
                  depth: 5,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE4F4FF), Color(0xFFDCE8FF)],
                          ),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: const Icon(Icons.verified_rounded, size: 42, color: ZnaykaTokens.brandBlue),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Пока нет ошибок',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ZnaykaTokens.textPrimary),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'Здесь появятся задания, в которых понадобится дополнительная практика. Ты отлично справляешься!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: ZnaykaTokens.textSecondary, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        return ListView(
          padding: EdgeInsets.fromLTRB(padding, 18, padding, 28),
          children: [
            const Text(
              'Работа над ошибками',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: ZnaykaTokens.textPrimary),
            ),
            const SizedBox(height: 5),
            Text(
              '${items.length} ${items.length == 1 ? 'задание' : 'заданий'} для повторения',
              style: const TextStyle(color: ZnaykaTokens.textSecondary),
            ),
            const SizedBox(height: 16),
            if (wide)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 430,
                  mainAxisExtent: 116,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) => _MistakeCard(
                  item: items[index],
                  onRemove: () => _remove(items[index]),
                ),
              )
            else
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _MistakeCard(item: item, onRemove: () => _remove(item)),
                ),
          ],
        );
      },
    );
  }

  Future<void> _remove(String item) async {
    await SaveManager.instance.removeMistake(item);
    if (mounted) setState(() {});
  }
}

class _MistakeCard extends StatelessWidget {
  const _MistakeCard({required this.item, required this.onRemove});

  final String item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      color: Colors.white,
      depth: 4,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1E4),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.refresh_rounded, color: Color(0xFFE58B35), size: 25),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, color: ZnaykaTokens.textPrimary),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Убрать из списка ошибок',
            onPressed: onRemove,
            icon: const Icon(Icons.check_circle_rounded, color: ZnaykaTokens.brandGreen),
          ),
        ],
      ),
    );
  }
}
