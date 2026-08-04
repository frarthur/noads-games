import 'package:game_engine/game_engine.dart';

import 'hashi_game.dart';

class HashiPlugin extends GamePlugin<HashiGame> {
  static const _metadata = GameMetadata(
    id: 'hashi',
    nameKey: 'Hashi',
    descriptionKey:
        'Reliez les \u00eeles avec des ponts pour atteindre leur valeur.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Reliez les îles avec des ponts (1 ou 2 ponts maximum entre deux îles).\n\n'
        'Règle 2 : Le nombre de ponts connectés à une île doit correspondre à son chiffre.\n\n'
        'Règle 3 : Les ponts ne peuvent pas se croiser et toutes les îles doivent être connectées.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  HashiGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return HashiGame(rows: 6, cols: 6, islandCount: 3);
      case GameDifficulty.medium:
        return HashiGame(rows: 8, cols: 8, islandCount: 5);
      case GameDifficulty.hard:
        return HashiGame(rows: 12, cols: 12, islandCount: 8);
      case GameDifficulty.expert:
        return HashiGame(rows: 15, cols: 15, islandCount: 12);
    }
  }
}
