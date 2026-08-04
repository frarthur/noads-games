import 'package:game_engine/game_engine.dart';

import 'blackjack_game.dart';

class BlackjackPlugin extends GamePlugin<BlackjackGame> {
  static const _metadata = GameMetadata(
    id: 'blackjack',
    nameKey: 'Blackjack',
    descriptionKey: 'Affrontez le croupier au blackjack.',
    category: GameCategory.casino,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Placez votre mise avant chaque main.\n\n'
        'Règle 2 : Le but est d\'obtenir 21 ou de s\'en approcher sans dépasser.\n\n'
        'Règle 3 : Vous pouvez Tirer, Rester, ou Doubler. Le croupier tire jusqu\'à 17.\n\n'
        'Règle 4 : Blackjack paie 3:2, victoire paie 1:1.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  BlackjackGame createGame(GameDifficulty difficulty) => BlackjackGame();
}
