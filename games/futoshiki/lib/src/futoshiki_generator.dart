import 'dart:math';

class FutoshikiGenerator {
  final Random _random = Random();

  List<List<int>> generateSolution(int size) {
    final grid = List.generate(size, (_) => List.filled(size, 0));
    _fillLatinSquare(grid, size);
    return grid;
  }

  bool _fillLatinSquare(List<List<int>> grid, int size) {
    int? row;
    int? col;
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (grid[r][c] == 0) {
          row = r;
          col = c;
          break;
        }
      }
      if (row != null) break;
    }
    if (row == null || col == null) return true;

    final numbers = List.generate(size, (i) => i + 1)..shuffle(_random);
    for (final num in numbers) {
      if (_isLatinValid(grid, size, row, col, num)) {
        grid[row][col] = num;
        if (_fillLatinSquare(grid, size)) return true;
        grid[row][col] = 0;
      }
    }
    return false;
  }

  bool _isLatinValid(
    List<List<int>> grid,
    int size,
    int row,
    int col,
    int num,
  ) {
    for (var c = 0; c < size; c++) {
      if (grid[row][c] == num) return false;
    }
    for (var r = 0; r < size; r++) {
      if (grid[r][col] == num) return false;
    }
    return true;
  }

  List<List<String?>> generateHorizontalInequalities(
    List<List<int>> solution,
    int size,
  ) {
    final result = List.generate(
      size,
      (_) => List<String?>.filled(size - 1, null),
    );
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size - 1; c++) {
        if (_random.nextBool()) {
          result[r][c] = solution[r][c] > solution[r][c + 1] ? '>' : '<';
        }
      }
    }
    return result;
  }

  List<List<String?>> generateVerticalInequalities(
    List<List<int>> solution,
    int size,
  ) {
    final result = List.generate(
      size - 1,
      (_) => List<String?>.filled(size, null),
    );
    for (var r = 0; r < size - 1; r++) {
      for (var c = 0; c < size; c++) {
        if (_random.nextBool()) {
          result[r][c] = solution[r][c] > solution[r + 1][c] ? '>' : '<';
        }
      }
    }
    return result;
  }

  List<List<int?>> generatePuzzle(
    List<List<int>> solution,
    int size,
    int cluesToRemove,
  ) {
    final puzzle = solution
        .map((r) => r.map((v) => v as int?).toList())
        .toList();
    final positions = <int>[];
    for (var i = 0; i < size * size; i++) {
      positions.add(i);
    }
    positions.shuffle(_random);
    for (var i = 0; i < cluesToRemove && i < positions.length; i++) {
      final pos = positions[i];
      final row = pos ~/ size;
      final col = pos % size;
      puzzle[row][col] = null;
    }
    return puzzle;
  }
}
