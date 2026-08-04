import 'package:game_engine/game_engine.dart';

import 'connect4_game.dart';

class Connect4Plugin extends GamePlugin<Connect4Game> {
  static const _metadata = GameMetadata(
    id: 'connect4',
    nameKey: 'Puissance 4',
    descriptionKey: 'Alignez 4 pions pour gagner contre l\'ordinateur.',
    category: GameCategory.plateau,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Vous jouez contre l\'ordinateur, chacun votre tour.\n\n'
        'Règle 2 : Cliquez sur une colonne pour y faire tomber votre pion.\n\n'
        'Règle 3 : Alignez 4 pions de votre couleur horizontalement, verticalement ou en diagonale pour gagner.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  Connect4Game createGame(GameDifficulty difficulty) {
    return Connect4Game();
  }
}
