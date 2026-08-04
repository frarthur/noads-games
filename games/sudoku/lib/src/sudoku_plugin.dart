import 'package:game_engine/game_engine.dart';

import 'sudoku_game.dart';

class SudokuPlugin extends GamePlugin<SudokuGame> {
  static const _metadata = GameMetadata(
    id: 'sudoku',
    nameKey: 'Sudoku',
    descriptionKey: 'Remplissez la grille de chiffres.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Remplissez la grille 9×9 avec les chiffres de 1 à 9.\n\n'
        'Règle 2 : Chaque ligne, colonne et bloc 3×3 doit contenir tous les chiffres sans répétition.\n\n'
        'Règle 3 : Certains chiffres sont déjà placés comme indices de départ.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  SudokuGame createGame(GameDifficulty difficulty) {
    final cluesToRemove = switch (difficulty) {
      GameDifficulty.easy => 30,
      GameDifficulty.medium => 40,
      GameDifficulty.hard => 50,
      GameDifficulty.expert => 60,
    };
    return SudokuGame(cluesToRemove: cluesToRemove);
  }
}
