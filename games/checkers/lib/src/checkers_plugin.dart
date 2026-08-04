import 'package:game_engine/game_engine.dart';

import 'checkers_game.dart';

class CheckersPlugin extends GamePlugin<CheckersGame> {
  static const _metadata = GameMetadata(
    id: 'checkers',
    nameKey: 'Dames',
    descriptionKey: 'Affrontez l\'ordinateur aux dames.',
    category: GameCategory.plateau,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Déplacez vos pions en diagonale vers l\'avant.\n\n'
        'Règle 2 : Sautez par-dessus les pions adverses pour les capturer.\n\n'
        'Règle 3 : Atteignez la dernière rangée pour obtenir une dame.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  CheckersGame createGame(GameDifficulty difficulty) {
    return CheckersGame();
  }
}
