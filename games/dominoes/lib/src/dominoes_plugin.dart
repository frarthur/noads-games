import 'package:game_engine/game_engine.dart';

import 'dominoes_game.dart';

class DominoesPlugin extends GamePlugin<DominoesGame> {
  static const _metadata = GameMetadata(
    id: 'dominoes',
    nameKey: 'Dominos',
    descriptionKey: 'Affrontez l\'ordinateur aux dominos.',
    category: GameCategory.plateau,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Chaque joueur pioche 7 dominos.\n\n'
        'Règle 2 : Posez un domino dont une extrémité correspond.\n\n'
        'Règle 3 : Piochez si vous ne pouvez pas jouer. Le premier à vider sa main gagne.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  DominoesGame createGame(GameDifficulty difficulty) {
    return DominoesGame();
  }
}
