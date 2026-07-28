import 'package:flutter/material.dart';
import 'package:game_engine/game_engine.dart';
import 'package:game_2048/game_2048.dart';
import 'package:game_memory/game_memory.dart';
import 'package:game_snake/game_snake.dart';
import 'package:game_sudoku/game_sudoku.dart';
import 'package:game_tetris/game_tetris.dart';

import '../../l10n/app_localizations.dart';

mixin GameRegistry {
  static List<GameMetadata> getAllGames(AppLocalizations l10n) {
    return [
      _metadataWithI18n(SnakePlugin().metadata, l10n),
      _metadataWithI18n(TetrisPlugin().metadata, l10n),
      _metadataWithI18n(TwentyFortyEightPlugin().metadata, l10n),
      _metadataWithI18n(SudokuPlugin().metadata, l10n),
      _metadataWithI18n(MemoryPlugin().metadata, l10n),
    ];
  }

  static GameMetadata _metadataWithI18n(
    GameMetadata meta,
    AppLocalizations l10n,
  ) {
    return GameMetadata(
      id: meta.id,
      nameKey: _localizeGameName(meta.id, l10n),
      descriptionKey: _localizeGameDesc(meta.id, l10n),
      category: meta.category,
      difficulties: meta.difficulties,
    );
  }

  static String _localizeGameName(String id, AppLocalizations l10n) {
    switch (id) {
      case 'snake':
        return l10n.game_snake_name;
      case 'tetris':
        return l10n.game_tetris_name;
      case '2048':
        return l10n.game_2048_name;
      case 'sudoku':
        return l10n.game_sudoku_name;
      case 'memory':
        return l10n.game_memory_name;
      default:
        return id;
    }
  }

  static String _localizeGameDesc(String id, AppLocalizations l10n) {
    switch (id) {
      case 'snake':
        return l10n.game_snake_desc;
      case 'tetris':
        return l10n.game_tetris_desc;
      case '2048':
        return l10n.game_2048_desc;
      case 'sudoku':
        return l10n.game_sudoku_desc;
      case 'memory':
        return l10n.game_memory_desc;
      default:
        return '';
    }
  }

  static GamePlugin<GameInstance> createPlugin(String gameId) {
    switch (gameId) {
      case 'snake':
        return SnakePlugin();
      case 'tetris':
        return TetrisPlugin();
      case '2048':
        return TwentyFortyEightPlugin();
      case 'sudoku':
        return SudokuPlugin();
      case 'memory':
        return MemoryPlugin();
      default:
        throw ArgumentError('Unknown game: $gameId');
    }
  }

  static Widget createGameScreen(
    BuildContext context,
    GameInstance game,
    String gameId,
  ) {
    switch (gameId) {
      case 'snake':
        return SnakeScreen(game: game as SnakeGame);
      case 'tetris':
        return TetrisScreen(game: game as TetrisGame);
      case '2048':
        return TwentyFortyEightScreen(game: game as TwentyFortyEightGame);
      case 'sudoku':
        return SudokuScreen(game: game as SudokuGame);
      case 'memory':
        return MemoryScreen(game: game as MemoryGame);
      default:
        throw ArgumentError('Unknown game: $gameId');
    }
  }
}
