import 'package:game_engine/game_engine.dart';

import 'hidato_game.dart';

class HidatoPlugin extends GamePlugin<HidatoGame> {
  static const _metadata = GameMetadata(
    id: 'hidato',
    nameKey: 'Hidato',
    descriptionKey: 'Reliez les nombres consécutifs.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Remplissez la grille avec des nombres consécutifs à partir de 1.\n\n'
        'Règle 2 : Chaque nombre doit être adjacent (horizontal, vertical ou diagonal) au nombre précédent.\n\n'
        'Règle 3 : Le départ et l\'arrivée sont déjà marqués. Reliez tous les nombres pour former un chemin continu.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  HidatoGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return HidatoGame(size: 5, numGiven: 8);
      case GameDifficulty.medium:
        return HidatoGame(size: 6, numGiven: 10);
      case GameDifficulty.hard:
        return HidatoGame(size: 8, numGiven: 12);
      case GameDifficulty.expert:
        return HidatoGame(size: 8, numGiven: 8);
    }
  }
}
