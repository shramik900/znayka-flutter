import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import 'clay_card.dart';

/// Compact progress surface shared by subject and learning overview screens.
class LearningProgressCard extends StatelessWidget {
  const LearningProgressCard({
    super.key,
    required this.title,
    required this.value,
    this.caption,
    this.accent = ZnaykaTokens.brandBlue,
  }) : assert(value >= 0 && value <= 1);

  final String title;
  final double value;
  final String? caption;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final percent = (value * 100).round();
    return ClayCard(
      padding: const EdgeInsets.all(ZnaykaTokens.space16),
      radius: ZnaykaTokens.radiusLarge,
      depth: 5,
      animate: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: ZnaykaTokens.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              const SizedBox(width: ZnaykaTokens.space8),
              Text(
                '$percent%',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ],
          ),
          const SizedBox(height: ZnaykaTokens.space12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 9,
              backgroundColor: ZnaykaTokens.borderSubtle,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: ZnaykaTokens.space8),
            Text(
              caption!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: ZnaykaTokens.textSecondary,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}
