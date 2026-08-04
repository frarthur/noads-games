import 'package:game_engine/game_engine.dart';

import 'twelve_thirty_game.dart';

class TwelveThirtyPlugin extends GamePlugin<TwelveThirtyGame> {
  static const _metadata = GameMetadata(
    id: 'twelve_thirty',
    nameKey: 'game_twelve_thirty_name',
    descriptionKey: 'game_twelve_thirty_desc',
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
        'R�gle 1 : Lancez les d�s et choisissez de viser un total ≤12 ou ≥30.\n\n'
        'R�gle 2 : Si vous r�ussissez, vous marquez des points. Sinon, vous en perdez.\n\n'
        'R�gle 3 : Le premier joueur � atteindre le score cible remporte la partie.\n\n'
        'Mode 2 joueurs (Moyen) : Deux joueurs jouent en alternance.\n\n'
        'Mode Table de score (Difficile) : D�finissez les valeurs des d�s manuellement.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  TwelveThirtyGame createGame(GameDifficulty difficulty) {
    return TwelveThirtyGame(difficulty: difficulty);
  }
}
