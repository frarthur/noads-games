import 'package:game_engine/game_engine.dart';

import 'tictactoe_game.dart';

class TicTacToePlugin extends GamePlugin<TicTacToeGame> {
  static const _metadata = GameMetadata(
    id: 'tictactoe',
    nameKey: 'Tic Tac Toe',
    descriptionKey: 'Affrontez l\'ordinateur au Morpion.',
    category: GameCategory.reflexion,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Vous jouez avec les X, l\'ordinateur joue avec les O.\n\n'
        'Règle 2 : Placez votre pion dans une case vide à tour de rôle.\n\n'
        'Règle 3 : Alignez trois de vos pions horizontalement, verticalement ou en diagonale pour gagner.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  TicTacToeGame createGame(GameDifficulty difficulty) {
    return TicTacToeGame();
  }
}
