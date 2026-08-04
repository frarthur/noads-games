import 'package:game_engine/game_engine.dart';

import 'takuzu_game.dart';

class TakuzuPlugin extends GamePlugin<TakuzuGame> {
  static const _metadata = GameMetadata(
    id: 'takuzu',
    nameKey: 'Takuzu',
    descriptionKey: 'Remplissez la grille de chiffres.',
    category: GameCategory.reflexion,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
      GameDifficulty.hard,
      GameDifficulty.expert,
    ],
    rules:
        'Règle 1 : Remplissez la grille avec des 0 et des 1.\n\n'
        'Règle 2 : Aucune ligne ou colonne ne doit contenir trois chiffres identiques consécutifs.\n\n'
        'Règle 3 : Chaque ligne et colonne doit contenir autant de 0 que de 1.\n\n'
        'Règle 4 : Aucune ligne ou colonne ne peut être identique à une autre.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  TakuzuGame createGame(GameDifficulty difficulty) {
    final cluesToRemove = switch (difficulty) {
      GameDifficulty.easy => 4,
      GameDifficulty.medium => 6,
      GameDifficulty.hard => 8,
      GameDifficulty.expert => 10,
      GameDifficulty.master => 12,
    };
    return TakuzuGame(cluesToRemove: cluesToRemove);
  }
}
