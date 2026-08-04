import 'package:game_engine/game_engine.dart';

import 'mahjong_game.dart';

class MahjongPlugin extends GamePlugin<MahjongGame> {
  static const _metadata = GameMetadata(
    id: 'mahjong',
    nameKey: 'Mahjong Solitaire',
    descriptionKey: 'Retirez toutes les tuiles par paires correspondantes.',
    category: GameCategory.plateau,
    difficulties: [GameDifficulty.easy],
    rules:
        'Règle 1 : Sélectionnez deux tuiles libres identiques.\n\n'
        'Règle 2 : Une tuile est libre si elle n\'est pas couverte et a au moins un côté libre.\n\n'
        'Règle 3 : Retirez toutes les tuiles pour gagner.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  MahjongGame createGame(GameDifficulty difficulty) {
    return MahjongGame();
  }
}
