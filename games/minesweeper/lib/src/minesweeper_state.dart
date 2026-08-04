import 'package:game_engine/game_engine.dart';

import 'minesweeper_generator.dart';

class MinesweeperState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<CellState>> cells;
  final List<List<int>> adjacentCounts;
  final int remainingMines;
  final bool flagMode;
  final int rows;
  final int cols;

  MinesweeperState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.cells,
    required this.adjacentCounts,
    required this.remainingMines,
    this.flagMode = false,
    required this.rows,
    required this.cols,
  });

  MinesweeperState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<CellState>>? cells,
    List<List<int>>? adjacentCounts,
    int? remainingMines,
    bool? flagMode,
  }) {
    return MinesweeperState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      cells: cells ?? this.cells,
      adjacentCounts: adjacentCounts ?? this.adjacentCounts,
      remainingMines: remainingMines ?? this.remainingMines,
      flagMode: flagMode ?? this.flagMode,
      rows: rows,
      cols: cols,
    );
  }
}
