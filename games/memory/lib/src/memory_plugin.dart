import 'package:game_engine/game_engine.dart';

import 'memory_game.dart';

class MemoryPlugin extends GamePlugin<MemoryGame> {
  static const _metadata = GameMetadata(
    id: 'memory',
    nameKey: 'Memory',
    descriptionKey: 'Retrouvez les paires de cartes identiques.',
    category: GameCategory.memoire,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
    ],
    rules:
        'Règle 1 : Retournez deux cartes à la fois pour trouver des paires identiques.\n\n'
        'Règle 2 : Si les deux cartes sont identiques, elles restent visibles. Sinon, elles se retournent.\n\n'
        'Règle 3 : Retrouvez toutes les paires pour gagner la partie.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  MemoryGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return MemoryGame(cols: 4, rows: 4);
      case GameDifficulty.medium:
        return MemoryGame(cols: 6, rows: 4);
      case GameDifficulty.hard:
        return MemoryGame(cols: 6, rows: 6);
      case GameDifficulty.expert:
        return MemoryGame(cols: 6, rows: 6);
    }
  }
}
