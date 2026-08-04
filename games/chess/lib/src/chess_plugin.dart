import 'package:game_engine/game_engine.dart';

import 'chess_game.dart';

class ChessPlugin extends GamePlugin<ChessGame> {
  static const _metadata = GameMetadata(
    id: 'chess',
    nameKey: 'Echecs',
    descriptionKey: 'Affrontez l\'ordinateur aux échecs.',
    category: GameCategory.plateau,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Chaque pièce se déplace selon ses règles spécifiques.\n\n'
        'Règle 2 : Mettez le roi adverse en échec et mat pour gagner.\n\n'
        'Règle 3 : Le roque, la prise en passant et la promotion sont inclus.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  ChessGame createGame(GameDifficulty difficulty) {
    return ChessGame();
  }
}
