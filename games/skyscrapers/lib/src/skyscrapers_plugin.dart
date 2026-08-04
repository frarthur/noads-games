import 'package:game_engine/game_engine.dart';

import 'skyscrapers_game.dart';

class SkyscrapersPlugin extends GamePlugin<SkyscrapersGame> {
  static const _metadata = GameMetadata(
    id: 'skyscrapers',
    nameKey: 'Skyscrapers',
    descriptionKey: 'Remplissez la grille avec des gratte-ciels.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Remplissez la grille avec des gratte-ciel de hauteurs 1 à N.\n\n'
        'Règle 2 : Chaque hauteur doit apparaître une seule fois par ligne et par colonne.\n\n'
        'Règle 3 : Les indices sur les bords indiquent combien de gratte-ciel sont visibles depuis cette direction.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  SkyscrapersGame createGame(GameDifficulty difficulty) {
    final size = switch (difficulty) {
      GameDifficulty.easy => 4,
      GameDifficulty.medium => 5,
      GameDifficulty.hard => 6,
      GameDifficulty.expert => 7,
    };
    return SkyscrapersGame(size: size);
  }
}
