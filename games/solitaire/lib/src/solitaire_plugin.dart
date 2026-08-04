import 'package:game_engine/game_engine.dart';

import 'solitaire_game.dart';

class SolitairePlugin extends GamePlugin<SolitaireGame> {
  static const _metadata = GameMetadata(
    id: 'solitaire',
    nameKey: 'Solitaire',
    descriptionKey:
        'Le Solitaire classique (Klondike).',
    category: GameCategory.cartes,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    modeLabels: {
      GameDifficulty.easy: 'English',
      GameDifficulty.medium: 'French',
      GameDifficulty.hard: 'German',
      GameDifficulty.expert: 'Asymmetrical',
    },
    rules:
        'Règle 1 : Construisez 4 piles de fondation par couleur de l\'As au Roi.\n\n'
        'Règle 2 : Les colonnes du tableau se construisent en ordre décroissant, couleurs alternées.\n\n'
        'Règle 3 : Vous pouvez déplacer une carte ou une séquence de cartes.\n\n'
        'Règle 4 : Seul un Roi peut être placé sur une colonne vide.\n\n'
        'Règle 5 : Cliquez sur la pioche pour retourner 3 cartes.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  SolitaireGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return SolitaireGame(mode: SolitaireMode.english);
      case GameDifficulty.medium:
        return SolitaireGame(mode: SolitaireMode.french);
      case GameDifficulty.hard:
        return SolitaireGame(mode: SolitaireMode.german);
      case GameDifficulty.expert:
        return SolitaireGame(mode: SolitaireMode.asymmetrical);
    }
  }
}
