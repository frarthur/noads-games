import 'package:game_engine/game_engine.dart';

import 'tetris_game.dart';

class TetrisPlugin extends GamePlugin<TetrisGame> {
  static const _metadata = GameMetadata(
    id: 'tetris',
    nameKey: 'Tetris',
    descriptionKey: 'Le classique jeu de blocs.',
    category: GameCategory.arcade,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
    ],
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  TetrisGame createGame(GameDifficulty difficulty) {
    return TetrisGame();
  }
}
