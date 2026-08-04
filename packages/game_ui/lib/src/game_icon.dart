import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';

IconData gameCategoryIcon(GameCategory category) {
  switch (category) {
    case GameCategory.arcade:
      return Icons.videogame_asset;
    case GameCategory.reflexion:
      return Icons.psychology;
    case GameCategory.memoire:
      return Icons.memory;
    case GameCategory.cartes:
      return Icons.style;
    case GameCategory.plateau:
      return Icons.grid_on;
    case GameCategory.des:
      return Icons.casino;
    case GameCategory.casino:
      return Icons.diamond;
  }
}

String gameCategoryLabel(GameCategory category) {
  switch (category) {
    case GameCategory.arcade:
      return 'Arcade';
    case GameCategory.reflexion:
      return 'Reflexion';
    case GameCategory.memoire:
      return 'Memoire';
    case GameCategory.cartes:
      return 'Cartes';
    case GameCategory.plateau:
      return 'Plateau';
    case GameCategory.des:
      return 'Dés';
    case GameCategory.casino:
      return 'Casino';
  }
}

Color gameCategoryColor(GameCategory category, BuildContext context) {
  switch (category) {
    case GameCategory.arcade:
      return Colors.deepOrange;
    case GameCategory.reflexion:
      return Colors.indigo;
    case GameCategory.memoire:
      return Colors.teal;
    case GameCategory.cartes:
      return Colors.red;
    case GameCategory.plateau:
      return Colors.brown;
    case GameCategory.des:
      return Colors.deepPurple;
    case GameCategory.casino:
      return Colors.amber;
  }
}
