import 'package:game_engine/game_engine.dart';

import 'tetris_game.dart';

class TetrisPlugin extends GamePlugin<TetrisGame> {
  static const _metadata = GameMetadata(
    id: 'tetris',
    nameKey: 'Tetris',
    descriptionKey: 'Le classique jeu de blocs.',
    category: GameCategory.arcade,
    difficulties: [
      GameDifficulty.easy,
      GameDifficulty.medium,
    ],
    modeLabels: {
      GameDifficulty.easy: 'Normal',
      GameDifficulty.medium: 'Super Tetris',
    },
    rules:
        'Règle 1 : Les pièces tombent du haut de l\'écran. Déplacez-les et faites-les pivoter.\n\n'
        'Règle 2 : Complétez des lignes horizontales pour les faire disparaître et marquer des points.\n\n'
        'Règle 3 : La partie se termine si les pièces atteignent le haut de l\'écran.\n\n'
        'Mode Super : Glissez vers le HAUT pour mettre une pièce en réserve.',
  );

  @override
  GameMetadata get metadata => _metadata;

  @override
  TetrisGame createGame(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy: return TetrisGame(superMode: false);
      case GameDifficulty.medium: return TetrisGame(superMode: true);
      default: return TetrisGame(superMode: false);
    }
  }
}
