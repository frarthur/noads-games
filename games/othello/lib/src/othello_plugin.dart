import 'package:game_engine/game_engine.dart';

import 'othello_game.dart';

class OthelloPlugin extends GamePlugin<OthelloGame> {
  static const _metadata = GameMetadata(
    id: 'othello',
    nameKey: 'Othello',
    descriptionKey: 'Affrontez l\'ordinateur à Othello (Reversi).',
    category: GameCategory.plateau,
    difficulties: [GameDifficulty.easy, GameDifficulty.medium],
    rules:
        'Règle 1 : Placez un pion pour encadrer les pions adverses.\n\n'
        'Règle 2 : Les pions encadrés sont retournés.\n\n'
        'Règle 3 : Le joueur avec le plus de pions gagne.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  OthelloGame createGame(GameDifficulty difficulty) {
    final size = difficulty == GameDifficulty.easy ? 6 : 8;
    return OthelloGame(boardSize: size);
  }
}
