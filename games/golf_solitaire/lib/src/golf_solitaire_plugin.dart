import 'package:game_engine/game_engine.dart';

import 'golf_solitaire_game.dart';

class GolfSolitairePlugin extends GamePlugin<GolfSolitaireGame> {
  static const _metadata = GameMetadata(
    id: 'golf_solitaire',
    nameKey: 'Golf Solitaire',
    descriptionKey:
        'Retirez les cartes du tableau dont la valeur diffère de 1 par rapport à la carte visible.',
    category: GameCategory.cartes,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Retirez les cartes qui sont 1 au-dessus ou 1 en-dessous de la carte visible de la pioche.\n\n'
        'Règle 2 : L\'As boucle : il est adjacent au 2 et au Roi.\n\n'
        'Règle 3 : Seules les cartes du dessus de chaque colonne peuvent être retirées.\n\n'
        'Règle 4 : Utilisez la pioche pour changer la carte de référence.\n\n'
        'Règle 5 : Videz toutes les colonnes pour gagner.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  GolfSolitaireGame createGame(GameDifficulty difficulty) {
    return GolfSolitaireGame();
  }
}
