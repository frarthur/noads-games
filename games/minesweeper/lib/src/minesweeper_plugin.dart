import 'package:game_engine/game_engine.dart';

import 'minesweeper_game.dart';

class MinesweeperPlugin extends GamePlugin<MinesweeperGame> {
  static const _metadata = GameMetadata(
    id: 'minesweeper',
    nameKey: 'Démineur',
    descriptionKey: 'Découvrez toutes les cases sans toucher une mine.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Cliquez sur les cases pour les découvrir.\n\n'
        'Règle 2 : Les chiffres indiquent combien de mines se trouvent dans les 8 cases adjacentes.\n\n'
        'Règle 3 : Appuyez longuement pour placer un drapeau sur une mine suspectée.\n\n'
        'Règle 4 : Découvrez toutes les cases sans mine pour gagner.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  MinesweeperGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return MinesweeperGame(rows: 8, cols: 8, mineCount: 10);
      case GameDifficulty.medium:
        return MinesweeperGame(rows: 12, cols: 12, mineCount: 25);
      case GameDifficulty.hard:
        return MinesweeperGame(rows: 12, cols: 16, mineCount: 50);
      case GameDifficulty.expert:
        return MinesweeperGame(rows: 14, cols: 20, mineCount: 80);
    }
  }
}
