import 'package:game_engine/game_engine.dart';

import 'kakuro_game.dart';

class KakuroPlugin extends GamePlugin<KakuroGame> {
  static const _metadata = GameMetadata(
    id: 'kakuro',
    nameKey: 'Kakuro',
    descriptionKey:
        'Remplissez la grille pour que chaque somme corresponde aux indices.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Remplissez les cases blanches avec des chiffres de 1 à 9.\n\n'
        'Règle 2 : La somme des chiffres d\'une série (horizontale ou verticale) doit correspondre à l\'indice.\n\n'
        'Règle 3 : Aucun chiffre ne peut se répéter dans une même série.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  KakuroGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return KakuroGame(rows: 4, cols: 4);
      case GameDifficulty.medium:
        return KakuroGame(rows: 6, cols: 6);
      case GameDifficulty.hard:
        return KakuroGame(rows: 8, cols: 8);
      case GameDifficulty.expert:
        return KakuroGame(rows: 10, cols: 10);
    }
  }
}
