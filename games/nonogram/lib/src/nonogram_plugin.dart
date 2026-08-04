import 'package:game_engine/game_engine.dart';

import 'nonogram_game.dart';

class NonogramPlugin extends GamePlugin<NonogramGame> {
  static const _metadata = GameMetadata(
    id: 'nonogram',
    nameKey: 'Nonogram',
    descriptionKey: 'Remplissez la grille selon les indices.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Utilisez les indices en bordure pour déterminer quelles cases remplir.\n\n'
        'Règle 2 : Les nombres indiquent des blocs consécutifs de cases remplies, dans l\'ordre.\n\n'
        'Règle 3 : Appuyez sur une case pour la remplir ou la vider. Résolvez l\'image cachée.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  NonogramGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return NonogramGame(size: 5, fillRatio: 0.48);
      case GameDifficulty.medium:
        return NonogramGame(size: 10, fillRatio: 0.50);
      case GameDifficulty.hard:
        return NonogramGame(size: 15, fillRatio: 0.52);
      case GameDifficulty.expert:
        return NonogramGame(size: 15, fillRatio: 0.58);
    }
  }
}
