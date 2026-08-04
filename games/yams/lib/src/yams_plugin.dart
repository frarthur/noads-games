import 'package:game_engine/game_engine.dart';

import 'yams_game.dart';

class YamsPlugin extends GamePlugin<YamsGame> {
  static const _metadata = GameMetadata(
    id: 'yams',
    nameKey: 'game_yams_name',
    descriptionKey: 'game_yams_desc',
    category: GameCategory.des,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
    ],
    modeLabels: {
      GameDifficulty.easy: '1 Joueur',
      GameDifficulty.medium: '2 Joueurs',
      GameDifficulty.hard: 'Vrais dés',
    },
    rules:
        'Régle 1 : Lancez 5 dés et choisissez une combinaison à remplir sur votre feuille de score.\n\n'
        'Régle 2 : Vous pouvez relancer les dés jusqu\'à deux fois par tour.\n\n'
        'Régle 3 : Chaque combinaison (brelan, full, suite, Yams, etc.) rapporte des points. Remplissez toutes les cases.\n\n'
        'Mode 2 joueurs (Moyen) : Deux joueurs alternent leurs tours sur le même appareil.\n\n'
        'Mode Table de score (Difficile) : Entrez vos scores manuellement.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  YamsGame createGame(GameDifficulty difficulty) {
    final isRealDice = difficulty == GameDifficulty.hard;
    final isTwoPlayer = difficulty == GameDifficulty.medium;
    return YamsGame(isTwoPlayer: isTwoPlayer, isRealDice: isRealDice);
  }
}
