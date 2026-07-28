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
