import 'package:game_engine/game_engine.dart';

import 'peg_solitaire_game.dart';

class PegSolitairePlugin extends GamePlugin<PegSolitaireGame> {
  static const _metadata = GameMetadata(
    id: 'peg_solitaire',
    nameKey: 'Solitaire',
    descriptionKey:
        'Sautez par-dessus les pions pour n\'en laisser qu\'un au centre.',
    category: GameCategory.plateau,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
    ],
    rules:
        'Règle 1 : Sélectionnez un pion et faites-le sauter par-dessus un pion adjacent vers une case vide.\n\n'
        'Règle 2 : Le pion sauté est retiré du plateau.\n\n'
        'Règle 3 : L\'objectif est de ne laisser qu\'un seul pion au centre du plateau.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  PegSolitaireGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return PegSolitaireGame(boardShape: BoardShape.english);
      case GameDifficulty.medium:
        return PegSolitaireGame(boardShape: BoardShape.european);
      case GameDifficulty.hard:
        return PegSolitaireGame(boardShape: BoardShape.triangle);
      case GameDifficulty.expert:
        return PegSolitaireGame(boardShape: BoardShape.european);
    }
  }
}
