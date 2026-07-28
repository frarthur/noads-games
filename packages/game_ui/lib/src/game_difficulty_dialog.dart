import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';

class GameDifficultyDialog extends StatelessWidget {
  final List<GameDifficulty> difficulties;
  final void Function(GameDifficulty) onSelected;

  const GameDifficultyDialog({
    super.key,
    required this.difficulties,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: const Text('Choisir la difficulté'),
      children: difficulties.map((d) {
        return SimpleDialogOption(
          onPressed: () {
            Navigator.of(context).pop();
            onSelected(d);
          },
          child: Text(_difficultyLabel(d)),
        );
      }).toList(),
    );
  }

  String _difficultyLabel(GameDifficulty d) {
    switch (d) {
      case GameDifficulty.easy:
        return 'Facile';
      case GameDifficulty.medium:
        return 'Moyen';
      case GameDifficulty.hard:
        return 'Difficile';
      case GameDifficulty.expert:
        return 'Expert';
    }
  }
}
