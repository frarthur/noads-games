import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';

class GameDifficultyDialog extends StatelessWidget {
  final List<GameDifficulty> difficulties;
  final void Function(GameDifficulty) onSelected;
  final Map<GameDifficulty, String>? labels;
  final String title;
  final String easyLabel;
  final String mediumLabel;
  final String hardLabel;
  final String expertLabel;

  const GameDifficultyDialog({
    super.key,
    required this.difficulties,
    required this.onSelected,
    this.labels,
    this.title = 'Choisir la difficulté',
    this.easyLabel = 'Facile',
    this.mediumLabel = 'Moyen',
    this.hardLabel = 'Difficile',
    this.expertLabel = 'Expert',
  });

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: Row(children: [
        IconButton(icon: const Icon(Icons.close), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () => Navigator.of(context).pop()),
        const SizedBox(width: 8),
        Text(title),
      ]),
      children: difficulties.map((d) {
        return SimpleDialogOption(
          onPressed: () {
            Navigator.of(context).pop();
            onSelected(d);
          },
          child: Text(labels?[d] ?? _difficultyLabel(d)),
        );
      }).toList(),
    );
  }

  String _difficultyLabel(GameDifficulty d) {
    switch (d) {
      case GameDifficulty.easy:
        return easyLabel;
      case GameDifficulty.medium:
        return mediumLabel;
      case GameDifficulty.hard:
        return hardLabel;
      case GameDifficulty.expert:
        return expertLabel;
    }
  }
}
