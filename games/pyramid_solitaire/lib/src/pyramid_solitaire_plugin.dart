import 'package:game_engine/game_engine.dart';

import 'pyramid_solitaire_game.dart';

class PyramidSolitairePlugin extends GamePlugin<PyramidSolitaireGame> {
  static const _metadata = GameMetadata(
    id: 'pyramid_solitaire',
    nameKey: 'Pyramid Solitaire',
    descriptionKey:
        'Éliminez les paires de cartes qui totalisent 13 dans la pyramide.',
    category: GameCategory.cartes,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Sélectionnez deux cartes dont la somme des valeurs est 13.\n\n'
        'Règle 2 : L\'As vaut 1, le Valet 11, la Dame 12 et le Roi 13.\n\n'
        'Règle 3 : Le Roi peut être retiré seul (valeur 13).\n\n'
        'Règle 4 : Les cartes doivent être découvertes (pas de cartes au-dessus).\n\n'
        'Règle 5 : Utilisez la pioche pour révéler une carte à utiliser avec une carte de la pyramide.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  PyramidSolitaireGame createGame(GameDifficulty difficulty) {
    return PyramidSolitaireGame();
  }
}
