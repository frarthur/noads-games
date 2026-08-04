import 'package:game_engine/game_engine.dart';

import 'futoshiki_game.dart';

class FutoshikiPlugin extends GamePlugin<FutoshikiGame> {
  static const _metadata = GameMetadata(
    id: 'futoshiki',
    nameKey: 'Futoshiki',
    descriptionKey: 'Remplissez la grille en respectant les inégalités.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Remplissez la grille avec des chiffres (de 1 à la taille de la grille).\n\n'
        'Règle 2 : Chaque chiffre doit apparaître une seule fois par ligne et par colonne.\n\n'
        'Règle 3 : Respectez les symboles d\'inégalité (< et >) entre les cases.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  FutoshikiGame createGame(GameDifficulty difficulty) {
    final size = switch (difficulty) {
      GameDifficulty.easy => 4,
      GameDifficulty.medium => 5,
      GameDifficulty.hard => 6,
      GameDifficulty.expert => 7,
    };
    return FutoshikiGame(size: size);
  }
}
