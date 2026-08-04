import 'package:game_engine/game_engine.dart';

import 'slitherlink_game.dart';

class SlitherlinkPlugin extends GamePlugin<SlitherlinkGame> {
  static const _metadata = GameMetadata(
    id: 'slitherlink',
    nameKey: 'Slitherlink',
    descriptionKey:
        'Tracez une boucle ferm\u00e9e unique en suivant les indices.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Tracez une boucle fermée unique en reliant des points sur la grille.\n\n'
        'Règle 2 : Le chiffre dans une case indique combien de ses 4 côtés font partie de la boucle.\n\n'
        'Règle 3 : La boucle ne doit pas se croiser ni avoir d\'embranchement.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  SlitherlinkGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return SlitherlinkGame(size: 5);
      case GameDifficulty.medium:
        return SlitherlinkGame(size: 7);
      case GameDifficulty.hard:
        return SlitherlinkGame(size: 10);
      case GameDifficulty.expert:
        return SlitherlinkGame(size: 12);
    }
  }
}
