import 'package:game_engine/game_engine.dart';

import 'snake_game.dart';

class SnakePlugin extends GamePlugin<SnakeGame> {
  static const _metadata = GameMetadata(
    id: 'snake',
    nameKey: 'Snake',
    descriptionKey: 'Le classique jeu du serpent. Mangez pour grandir !',
    category: GameCategory.arcade,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
    ],
    rules:
        'Règle 1 : Dirigez le serpent avec les touches directionnelles ou en glissant le doigt.\n\n'
        'Règle 2 : Mangez la nourriture qui apparaît pour grandir et marquer des points.\n\n'
        'Règle 3 : Évitez de heurter les murs ou la queue du serpent.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  SnakeGame createGame(GameDifficulty difficulty) {
    final tickMs = switch (difficulty) {
      GameDifficulty.easy => 250,
      GameDifficulty.medium => 150,
      GameDifficulty.hard => 80,
      GameDifficulty.expert => 50,
    };
    return SnakeGame(tickMs: tickMs);
  }
}
