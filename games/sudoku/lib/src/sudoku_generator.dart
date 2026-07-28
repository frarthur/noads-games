import 'dart:math';

class SudokuGenerator {
  final Random _random = Random();

  List<List<int>> generateSolution() {
    final grid = List.generate(9, (_) => List.filled(9, 0));
    _fillGrid(grid);
    return grid;
  }

  bool _fillGrid(List<List<int>> grid) {
    for (var row = 0; row < 9; row++) {
      for (var col = 0; col < 9; col++) {
        if (grid[row][col] == 0) {
          final numbers = List.generate(9, (i) => i + 1)..shuffle(_random);
          for (final num in numbers) {
            if (_isValid(grid, row, col, num)) {
              grid[row][col] = num;
              if (_fillGrid(grid)) return true;
              grid[row][col] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  bool _isValid(List<List<int>> grid, int row, int col, int num) {
    for (var x = 0; x < 9; x++) {
      if (grid[row][x] == num) return false;
    }
    for (var y = 0; y < 9; y++) {
      if (grid[y][col] == num) return false;
    }
    final boxRow = row - row % 3;
    final boxCol = col - col % 3;
    for (var y = boxRow; y < boxRow + 3; y++) {
      for (var x = boxCol; x < boxCol + 3; x++) {
        if (grid[y][x] == num) return false;
      }
    }
    return true;
  }

  List<List<int>> generatePuzzle(List<List<int>> solution, int cluesToRemove) {
    final puzzle = solution.map((r) => List<int>.from(r)).toList();
    final positions = <int>[];
    for (var i = 0; i < 81; i++) {
      positions.add(i);
    }
    positions.shuffle(_random);
    for (var i = 0; i < cluesToRemove && i < positions.length; i++) {
      final pos = positions[i];
      final row = pos ~/ 9;
      final col = pos % 9;
      puzzle[row][col] = 0;
    }
    return puzzle;
  }
}
