import 'package:game_engine/game_engine.dart';

import 'four_two_one_game.dart';

class FourTwoOnePlugin extends GamePlugin<FourTwoOneGame> {
  static const _metadata = GameMetadata(
    id: '421',
    nameKey: 'game_421_name',
    descriptionKey: 'game_421_desc',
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
        'R�gle 1 : Lancez les 3 d�s et tentez d\'obtenir la meilleure combinaison.\n\n'
        'R�gle 2 : La combinaison 4-2-1 est la plus forte.\n\n'
        'R�gle 3 : Vous pouvez relancer un ou plusieurs d�s pour am�liorer votre score.\n\n'
        'Mode 2 joueurs (Moyen) : Deux joueurs jouent 5 tours chacun sur le m�me appareil.\n\n'
        'Mode Table de score (Difficile) : Entrez vos scores manuellement.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  FourTwoOneGame createGame(GameDifficulty difficulty) {
    final isRealDice = difficulty == GameDifficulty.hard;
    final isTwoPlayer = difficulty == GameDifficulty.medium;
    return FourTwoOneGame(isTwoPlayer: isTwoPlayer, isRealDice: isRealDice);
  }
}
