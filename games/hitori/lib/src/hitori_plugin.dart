import 'package:game_engine/game_engine.dart';

import 'hitori_game.dart';

class HitoriPlugin extends GamePlugin<HitoriGame> {
  static const _metadata = GameMetadata(
    id: 'hitori',
    nameKey: 'Hitori',
    descriptionKey: 'Noircissez les cases pour \u00e9liminer les doublons.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Noircissez des cases pour éliminer les doublons dans chaque ligne et colonne.\n\n'
        'Règle 2 : Deux cases noires ne peuvent pas se toucher horizontalement ou verticalement.\n\n'
        'Règle 3 : Les cases blanches restantes doivent être toutes connectées.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  HitoriGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return HitoriGame(size: 5);
      case GameDifficulty.medium:
        return HitoriGame(size: 6);
      case GameDifficulty.hard:
        return HitoriGame(size: 7);
      case GameDifficulty.expert:
        return HitoriGame(size: 9);
    }
  }
}
