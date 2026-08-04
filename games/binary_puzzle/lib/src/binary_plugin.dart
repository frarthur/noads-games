import 'package:game_engine/game_engine.dart';

import 'binary_game.dart';

class BinaryPlugin extends GamePlugin<BinaryGame> {
  static const _metadata = GameMetadata(
    id: 'binary_puzzle',
    nameKey: 'Binary Puzzle',
    descriptionKey: 'Remplissez la grille de 0 et de 1.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Remplissez la grille avec des 0 et des 1.\n\n'
        'Règle 2 : Aucune ligne ou colonne ne doit contenir trois chiffres identiques consécutifs.\n\n'
        'Règle 3 : Chaque ligne et colonne doit contenir autant de 0 que de 1.\n\n'
        'Règle 4 : Aucune ligne ou colonne ne peut être identique à une autre.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  BinaryGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return BinaryGame(size: 6, minClues: 18);
      case GameDifficulty.medium:
        return BinaryGame(size: 8, minClues: 28);
      case GameDifficulty.hard:
        return BinaryGame(size: 10, minClues: 34);
      case GameDifficulty.expert:
        return BinaryGame(size: 12, minClues: 40);
    }
  }
}
