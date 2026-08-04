import 'package:flutter/material.dart';

class GameOverOverlay extends StatelessWidget {
  final bool won;
  final int score;
  final VoidCallback onRestart;
  final VoidCallback onQuit;
  final String victoryLabel;
  final String gameOverLabel;
  final String scoreLabel;
  final String playAgainLabel;
  final String quitLabel;

  const GameOverOverlay({
    super.key,
    required this.won,
    required this.score,
    required this.onRestart,
    required this.onQuit,
    this.victoryLabel = 'Victoire !',
    this.gameOverLabel = 'Partie terminée',
    this.scoreLabel = 'Score',
    this.playAgainLabel = 'Rejouer',
    this.quitLabel = 'Quitter',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  won ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                  size: 64,
                  color: won ? Colors.amber : Colors.grey,
                ),
                const SizedBox(height: 16),
                Text(
                  won ? victoryLabel : gameOverLabel,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$scoreLabel : $score',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: onRestart,
                  icon: const Icon(Icons.restart_alt),
                  label: Text(playAgainLabel),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: onQuit,
                  icon: const Icon(Icons.exit_to_app),
                  label: Text(quitLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
