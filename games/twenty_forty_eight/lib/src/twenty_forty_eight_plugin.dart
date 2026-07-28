import 'package:game_engine/game_engine.dart';

import 'twenty_forty_eight_game.dart';

class TwentyFortyEightPlugin extends GamePlugin<TwentyFortyEightGame> {
  static const _metadata = GameMetadata(
    id: '2048',
    nameKey: '2048',
    descriptionKey: 'Fusionnez les tuiles pour atteindre 2048 !',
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
  TwentyFortyEightGame createGame(GameDifficulty difficulty) {
    final size = switch (difficulty) {
      GameDifficulty.easy => 4,
      GameDifficulty.medium => 5,
      GameDifficulty.hard => 6,
      GameDifficulty.expert => 6,
    };
    return TwentyFortyEightGame(size: size);
  }
}
