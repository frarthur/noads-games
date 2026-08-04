import 'package:game_engine/game_engine.dart';

import 'fillomino_game.dart';

class FillominoPlugin extends GamePlugin<FillominoGame> {
  static const _metadata = GameMetadata(
    id: 'fillomino',
    nameKey: 'Fillomino',
    descriptionKey: 'Divisez la grille en régions de même taille.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Divisez la grille en régions appelées polyominos.\n\n'
        'Règle 2 : Chaque région doit contenir exactement le nombre de cases indiqué par le chiffre qu\'elle porte.\n\n'
        'Règle 3 : Deux régions de même taille ne peuvent pas être adjacentes.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  FillominoGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return FillominoGame(size: 5, numGiven: 7);
      case GameDifficulty.medium:
        return FillominoGame(size: 6, numGiven: 10);
      case GameDifficulty.hard:
        return FillominoGame(size: 8, numGiven: 14);
      case GameDifficulty.expert:
        return FillominoGame(size: 8, numGiven: 10);
    }
  }
}
