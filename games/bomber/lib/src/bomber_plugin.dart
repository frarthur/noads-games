import 'package:game_engine/game_engine.dart';

import 'bomber_game.dart';

class BomberPlugin extends GamePlugin<BomberGame> {
  static const _metadata = GameMetadata(
    id: 'bomber',
    nameKey: 'Bomber',
    descriptionKey: 'Découvrez les cases sans déclencher les bombes !',
    category: GameCategory.casino,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Choisissez le nombre de bombes cachées (1-24), puis placez votre mise.\n\n'
        'Règle 2 : Révélez les cases une par une. Chaque case sûre augmente le multiplicateur.\n\n'
        'Règle 3 : Encaisser à tout moment pour récupérer mise × multiplicateur.\n\n'
        'Règle 4 : Si vous révélez une bombe, vous perdez votre mise.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  BomberGame createGame(GameDifficulty difficulty) => BomberGame();
}
