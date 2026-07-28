import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';

import 'game_card.dart';

class GameGrid extends StatelessWidget {
  final List<GameMetadata> games;
  final void Function(GameMetadata game) onGameTap;
  final int crossAxisCount;

  const GameGrid({
    super.key,
    required this.games,
    required this.onGameTap,
    this.crossAxisCount = 2,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: games.length,
      itemBuilder: (context, index) {
        final game = games[index];
        return GameCard(
          metadata: game,
          onTap: () => onGameTap(game),
        );
      },
    );
  }
}
