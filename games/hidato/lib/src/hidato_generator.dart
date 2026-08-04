import 'dart:math';

class HidatoGenerator {
  final Random _random;

  HidatoGenerator({Random? random}) : _random = random ?? Random();

  static const _directions = [
    [-1, -1],
    [-1, 0],
    [-1, 1],
    [0, -1],
    [0, 1],
    [1, -1],
    [1, 0],
    [1, 1],
  ];

  List<List<int>> generateSolution(int size) {
    for (var attempt = 0; attempt < 500; attempt++) {
      final grid = List.generate(size, (_) => List.filled(size, 0));
      final startRow = _random.nextInt(size);
      final startCol = _random.nextInt(size);
      if (_buildPath(grid, startRow, startCol)) return grid;
    }
    throw StateError('Could not generate a Hidato solution of size $size');
  }

  bool _buildPath(List<List<int>> grid, int startRow, int startCol) {
    final size = grid.length;
    final total = size * size;
    grid[startRow][startCol] = 1;
    var currentRow = startRow;
    var currentCol = startCol;
    var num = 1;

    while (num < total) {
      final dirs = List<int>.generate(8, (i) => i)..shuffle(_random);
      var found = false;
      for (final d in dirs) {
        final nr = currentRow + _directions[d][0];
        final nc = currentCol + _directions[d][1];
        if (nr >= 0 && nr < size && nc >= 0 && nc < size && grid[nr][nc] == 0) {
          num++;
          grid[nr][nc] = num;
          currentRow = nr;
          currentCol = nc;
          found = true;
          break;
        }
      }
      if (!found) return false;
    }
    return true;
  }

  List<List<int?>> generatePuzzle(List<List<int>> solution, int numGiven) {
    final size = solution.length;
    final puzzle = solution
        .map((r) => r.map((v) => v as int?).toList())
        .toList();
    final total = size * size;
    final positions = <int>[];
    positions.add(0);
    positions.add(total - 1);
    final others = List.generate(total - 2, (i) => i + 1)..shuffle(_random);
    final extraNeeded = (numGiven - 2).clamp(0, others.length);
    positions.addAll(others.take(extraNeeded));
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        final idx = (solution[r][c] - 1);
        if (!positions.contains(idx)) {
          puzzle[r][c] = null;
        }
      }
    }
    return puzzle;
  }
}
