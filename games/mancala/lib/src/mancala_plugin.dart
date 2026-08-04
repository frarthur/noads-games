import 'package:game_engine/game_engine.dart';

import 'mancala_game.dart';

class MancalaPlugin extends GamePlugin<MancalaGame> {
  static const _metadata = GameMetadata(
    id: 'mancala',
    nameKey: 'Mancala',
    descriptionKey: 'Affrontez l\'ordinateur au Mancala.',
    category: GameCategory.plateau,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Choisissez un trou de votre côté pour distribuer les pierres.\n\n'
        'Règle 2 : Si la dernière pierre tombe dans votre grenier, rejouez.\n\n'
        'Règle 3 : Capturez les pierres adverses si la dernière pierre tombe dans un trou vide.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  MancalaGame createGame(GameDifficulty difficulty) {
    return MancalaGame();
  }
}
