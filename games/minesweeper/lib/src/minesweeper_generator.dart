import 'dart:math';

enum CellState { hidden, revealed, flagged }

class MinesweeperGenerator {
  final Random _random;

  MinesweeperGenerator({Random? random}) : _random = random ?? Random();

  List<List<bool>> generateMines({
    required int rows,
    required int cols,
    required int mineCount,
    int safeRow = -1,
    int safeCol = -1,
  }) {
    final total = rows * cols;
    final mines = List.generate(rows, (_) => List.filled(cols, false));
    final candidates = List.generate(total, (i) => i);

    if (safeRow >= 0 && safeCol >= 0) {
      final safeIndex = safeRow * cols + safeCol;
      candidates.remove(safeIndex);
    }

    candidates.shuffle(_random);

    for (var i = 0; i < mineCount && i < candidates.length; i++) {
      final pos = candidates[i];
      mines[pos ~/ cols][pos % cols] = true;
    }

    return mines;
  }

  List<List<int>> computeAdjacentCounts(
    List<List<bool>> mines, {
    required int rows,
    required int cols,
  }) {
    final counts = List.generate(rows, (_) => List.filled(cols, 0));
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (mines[r][c]) {
          counts[r][c] = -1;
          continue;
        }
        counts[r][c] = _countNeighborMines(mines, r, c, rows, cols);
      }
    }
    return counts;
  }

  int _countNeighborMines(
    List<List<bool>> mines,
    int row,
    int col,
    int rows,
    int cols,
  ) {
    var count = 0;
    for (var dr = -1; dr <= 1; dr++) {
      for (var dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final r = row + dr;
        final c = col + dc;
        if (r >= 0 && r < rows && c >= 0 && c < cols && mines[r][c]) {
          count++;
        }
      }
    }
    return count;
  }
}
