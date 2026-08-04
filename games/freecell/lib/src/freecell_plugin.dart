import 'package:game_engine/game_engine.dart';

import 'freecell_game.dart';

class FreeCellPlugin extends GamePlugin<FreeCellGame> {
  static const _metadata = GameMetadata(
    id: 'freecell',
    nameKey: 'FreeCell',
    descriptionKey:
        'Déplacez toutes les cartes vers les fondations en utilisant les cellules libres.',
    category: GameCategory.cartes,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Construisez 4 piles de fondation par couleur de l\'As au Roi.\n\n'
        'Règle 2 : Les colonnes se construisent en ordre décroissant, couleurs alternées.\n\n'
        'Règle 3 : Les cellules libres peuvent contenir une seule carte.\n\n'
        'Règle 4 : Une colonne vide peut recevoir n\'importe quelle carte.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  FreeCellGame createGame(GameDifficulty difficulty) {
    return FreeCellGame();
  }
}
