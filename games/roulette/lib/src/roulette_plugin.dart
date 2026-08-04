import 'package:game_engine/game_engine.dart';

import 'roulette_game.dart';

class RoulettePlugin extends GamePlugin<RouletteGame> {
  static const _metadata = GameMetadata(
    id: 'roulette',
    nameKey: 'Roulette',
    descriptionKey: 'Placez vos mises sur la roulette européenne.',
    category: GameCategory.casino,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Placez vos jetons sur le tapis de jeu.\n\n'
        'Règle 2 : La roulette européenne comporte 37 cases (0 à 36).\n\n'
        'Règle 3 : Gains - Plein 35:1, Cheval 17:1, Transversale 11:1, Carré 8:1, '
        'Couleur/Parité/Douzaine/Colonne 1:1.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  RouletteGame createGame(GameDifficulty difficulty) => RouletteGame();
}
