import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';

import 'game_icon.dart';

class GameCard extends StatelessWidget {
  final GameMetadata metadata;
  final VoidCallback onTap;
  final bool showCategory;

  const GameCard({
    super.key,
    required this.metadata,
    required this.onTap,
    this.showCategory = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = gameCategoryColor(metadata.category, context);

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              gameCategoryIcon(metadata.category),
              size: 48,
              color: color,
            ),
            const SizedBox(height: 8),
            Text(
              metadata.nameKey,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (showCategory) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: color.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  gameCategoryLabel(metadata.category),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: color,
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
