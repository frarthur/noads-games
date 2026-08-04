import 'package:flutter/material.dart';

class GamePauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onQuit;
  final String pauseLabel;
  final String resumeLabel;
  final String restartLabel;
  final String quitLabel;

  const GamePauseOverlay({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onQuit,
    this.pauseLabel = 'Pause',
    this.resumeLabel = 'Reprendre',
    this.restartLabel = 'Recommencer',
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
                const Icon(Icons.pause_circle, size: 64),
                const SizedBox(height: 16),
                Text(
                  pauseLabel,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: onResume,
                  icon: const Icon(Icons.play_arrow),
                  label: Text(resumeLabel),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: onRestart,
                  icon: const Icon(Icons.refresh),
                  label: Text(restartLabel),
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
