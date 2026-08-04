import 'package:game_engine/game_engine.dart';

import 'pinguin_game.dart';

class PinguinPlugin extends GamePlugin<PinguinGame> {
  static const _metadata = GameMetadata(
    id: 'pinguin',
    nameKey: 'Pinguin',
    descriptionKey:
        'Le pingouin traverse les blocs. Récupérez vos gains avant qu\'il ne tombe !',
    category: GameCategory.casino,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Placez votre mise avant le départ du pingouin.\n\n'
        'Règle 2 : Le pingouin avance de bloc en bloc. Le multiplicateur augmente à chaque bloc.\n\n'
        'Règle 3 : Récupérez vos gains (mise × multiplicateur) avant que le bloc ne s\'effondre.\n\n'
        'Règle 4 : Si le pingouin tombe avant que vous n\'ayez encaissé, vous perdez votre mise.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  PinguinGame createGame(GameDifficulty difficulty) => PinguinGame();
}
