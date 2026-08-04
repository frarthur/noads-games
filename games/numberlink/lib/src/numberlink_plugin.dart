import 'package:game_engine/game_engine.dart';

import 'numberlink_game.dart';

class NumberlinkPlugin extends GamePlugin<NumberlinkGame> {
  static const _metadata = GameMetadata(
    id: 'numberlink',
    nameKey: 'Numberlink',
    descriptionKey: 'Reliez les paires de chiffres sans croiser les chemins.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Reliez chaque paire de chiffres identiques par un chemin continu.\n\n'
        'Règle 2 : Les chemins ne doivent pas se croiser ni se chevaucher.\n\n'
        'Règle 3 : Chaque case de la grille doit être utilisée par un chemin.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  NumberlinkGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return NumberlinkGame(size: 4, pairs: 3);
      case GameDifficulty.medium:
        return NumberlinkGame(size: 6, pairs: 8);
      case GameDifficulty.hard:
        return NumberlinkGame(size: 8, pairs: 14);
      case GameDifficulty.expert:
        return NumberlinkGame(size: 10, pairs: 22);
    }
  }
}
