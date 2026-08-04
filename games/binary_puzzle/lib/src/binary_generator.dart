import 'dart:math';

/// Generates Binary Puzzle (Takuzu) grids.
///
/// A valid solution is an [size] x [size] grid (size even) such that:
///  - each row and column contains exactly size / 2 zeros and ones,
///  - no more than two identical digits are adjacent in a row or column,
///  - all rows are distinct and all columns are distinct.
///
/// The generator fills the grid with a randomized backtracking search, then
/// removes digits one by one while checking that the puzzle keeps a unique
/// solution.
class BinaryGenerator {
  final Random _random;

  BinaryGenerator({Random? random}) : _random = random ?? Random();

  /// Generates a random valid solution grid of the given [size].
  List<List<int>> generateSolution(int size) {
    assert(size.isEven && size >= 2, 'size must be an even number >= 2');
    for (var attempt = 0; attempt < 100; attempt++) {
      final grid = List.generate(size, (_) => List.filled(size, -1));
      if (_fill(grid, 0, 0)) {
        return grid;
      }
    }
    throw StateError('Could not generate a solution of size $size');
  }

  /// Removes digits from [solution] while keeping a unique solution.
  ///
  /// [minClues] is the minimum number of filled cells to keep.
  List<List<int?>> generatePuzzle(
    List<List<int>> solution, {
    required int minClues,
  }) {
    final size = solution.length;
    final puzzle = <List<int?>>[
      for (final row in solution) <int?>[...row],
    ];
    final positions = List.generate(size * size, (i) => i)..shuffle(_random);
    var clues = size * size;
    for (final pos in positions) {
      if (clues <= minClues) break;
      final row = pos ~/ size;
      final col = pos % size;
      final removed = puzzle[row][col];
      puzzle[row][col] = null;
      if (countSolutions(puzzle, limit: 2) != 1) {
        puzzle[row][col] = removed;
      } else {
        clues--;
      }
    }
    return puzzle;
  }

  /// Counts the number of solutions of [puzzle], stopping at [limit].
  int countSolutions(List<List<int?>> puzzle, {int limit = 2}) {
    final grid = <List<int>>[
      for (final row in puzzle) [for (final cell in row) cell ?? -1],
    ];
    return _countSolve(grid, 0, 0, limit);
  }

  /// Returns true when [grid] respects all Binary Puzzle rules.
  bool isValidSolution(List<List<int>> grid) {
    final size = grid.length;
    if (size.isOdd || size < 2) return false;
    final half = size ~/ 2;

    for (var r = 0; r < size; r++) {
      if (grid[r].length != size) return false;
      var zeros = 0;
      var ones = 0;
      for (var c = 0; c < size; c++) {
        final value = grid[r][c];
        if (value == 0) {
          zeros++;
        } else if (value == 1) {
          ones++;
        } else {
          return false;
        }
      }
      if (zeros != half || ones != half) return false;
      for (var c = 2; c < size; c++) {
        if (grid[r][c] == grid[r][c - 1] && grid[r][c - 1] == grid[r][c - 2]) {
          return false;
        }
      }
    }

    for (var c = 0; c < size; c++) {
      var zeros = 0;
      var ones = 0;
      for (var r = 0; r < size; r++) {
        if (grid[r][c] == 0) {
          zeros++;
        } else if (grid[r][c] == 1) {
          ones++;
        }
      }
      if (zeros != half || ones != half) return false;
      for (var r = 2; r < size; r++) {
        if (grid[r][c] == grid[r - 1][c] && grid[r - 1][c] == grid[r - 2][c]) {
          return false;
        }
      }
    }

    for (var r = 1; r < size; r++) {
      for (var p = 0; p < r; p++) {
        var same = true;
        for (var c = 0; c < size; c++) {
          if (grid[p][c] != grid[r][c]) {
            same = false;
            break;
          }
        }
        if (same) return false;
      }
    }

    for (var c = 1; c < size; c++) {
      for (var p = 0; p < c; p++) {
        var same = true;
        for (var r = 0; r < size; r++) {
          if (grid[r][p] != grid[r][c]) {
            same = false;
            break;
          }
        }
        if (same) return false;
      }
    }

    return true;
  }

  bool _fill(List<List<int>> grid, int row, int col) {
    final size = grid.length;
    if (row == size) return true;
    if (col == size) {
      if (_rowIsDuplicate(grid, row)) return false;
      return _fill(grid, row + 1, 0);
    }
    final values = _random.nextBool() ? const [0, 1] : const [1, 0];
    for (final value in values) {
      if (!_canPlace(grid, row, col, value)) continue;
      grid[row][col] = value;
      if (row == size - 1 && _columnIsDuplicate(grid, col)) {
        grid[row][col] = -1;
        continue;
      }
      if (_fill(grid, row, col + 1)) return true;
      grid[row][col] = -1;
    }
    return false;
  }

  int _countSolve(List<List<int>> grid, int row, int col, int limit) {
    final size = grid.length;
    if (row == size) return 1;
    if (col == size) {
      if (_rowIsDuplicate(grid, row)) return 0;
      return _countSolve(grid, row + 1, 0, limit);
    }
    if (grid[row][col] != -1) {
      if (row == size - 1 && _columnIsDuplicate(grid, col)) return 0;
      return _countSolve(grid, row, col + 1, limit);
    }
    var count = 0;
    for (final value in const [0, 1]) {
      if (!_canPlace(grid, row, col, value)) continue;
      grid[row][col] = value;
      if (row == size - 1 && _columnIsDuplicate(grid, col)) {
        grid[row][col] = -1;
        continue;
      }
      count += _countSolve(grid, row, col + 1, limit);
      grid[row][col] = -1;
      if (count >= limit) break;
    }
    return count;
  }

  bool _canPlace(List<List<int>> grid, int row, int col, int value) {
    final size = grid.length;
    if (col >= 2 &&
        grid[row][col - 1] == value &&
        grid[row][col - 2] == value) {
      return false;
    }
    if (row >= 2 &&
        grid[row - 1][col] == value &&
        grid[row - 2][col] == value) {
      return false;
    }

    final half = size ~/ 2;
    var rowZeros = 0;
    var rowOnes = 0;
    for (var c = 0; c < size; c++) {
      if (grid[row][c] == 0) rowZeros++;
      if (grid[row][c] == 1) rowOnes++;
    }
    if (value == 0) {
      rowZeros++;
    } else {
      rowOnes++;
    }
    if (rowZeros > half || rowOnes > half) return false;

    var colZeros = 0;
    var colOnes = 0;
    for (var r = 0; r < size; r++) {
      if (grid[r][col] == 0) colZeros++;
      if (grid[r][col] == 1) colOnes++;
    }
    if (value == 0) {
      colZeros++;
    } else {
      colOnes++;
    }
    if (colZeros > half || colOnes > half) return false;

    return true;
  }

  bool _rowIsDuplicate(List<List<int>> grid, int row) {
    for (var r = 0; r < row; r++) {
      var same = true;
      for (var c = 0; c < grid.length; c++) {
        if (grid[r][c] != grid[row][c]) {
          same = false;
          break;
        }
      }
      if (same) return true;
    }
    return false;
  }

  bool _columnIsDuplicate(List<List<int>> grid, int col) {
    final size = grid.length;
    for (var c = 0; c < col; c++) {
      var same = true;
      for (var r = 0; r < size; r++) {
        if (grid[r][c] != grid[r][col]) {
          same = false;
          break;
        }
      }
      if (same) return true;
    }
    return false;
  }
}
