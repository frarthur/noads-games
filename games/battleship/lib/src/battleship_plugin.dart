import 'package:game_engine/game_engine.dart';

import 'battleship_game.dart';

class BattleshipPlugin extends GamePlugin<BattleshipGame> {
  static const _metadata = GameMetadata(
    id: 'battleship',
    nameKey: 'Bataille Navale',
    descriptionKey: 'Affrontez l\'ordinateur à la bataille navale.',
    category: GameCategory.plateau,
    difficulties: [GameDifficulty.easy, GameDifficulty.medium],
    rules:
        'Règle 1 : Placez vos navires sur la grille.\n\n'
        'Règle 2 : Tirez à tour de rôle sur la grille ennemie.\n\n'
        'Règle 3 : Coulez tous les navires ennemis pour gagner.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  BattleshipGame createGame(GameDifficulty difficulty) {
    final size = difficulty == GameDifficulty.easy ? 7 : 10;
    return BattleshipGame(boardSize: size);
  }
}
