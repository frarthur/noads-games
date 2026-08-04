import 'dart:math';

class HitoriGenerator {
  final Random _random = Random();

  List<List<int>> generatePuzzle(int size) {
    final grid = List.generate(size, (_) => List.filled(size, 0));
    _fillGrid(grid, size);

    final shaded = List.generate(size, (_) => List.filled(size, false));
    final maxShaded = (size * size * 0.2).round();
    var shadedCount = 0;
    final positions = <List<int>>[];
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        positions.add([r, c]);
      }
    }
    positions.shuffle(_random);

    for (final pos in positions) {
      if (shadedCount >= maxShaded) break;
      final r = pos[0];
      final c = pos[1];
      if (shaded[r][c]) continue;
      if (_hasAdjacentTrue(shaded, r, c, size)) continue;

      final candidates = <int>[];
      for (var x = 0; x < size; x++) {
        if (x != c && !shaded[r][x]) {
          candidates.add(grid[r][x]);
        }
      }
      for (var y = 0; y < size; y++) {
        if (y != r && !shaded[y][c]) {
          candidates.add(grid[y][c]);
        }
      }

      final current = grid[r][c];
      candidates.removeWhere((n) => n == current);
      if (candidates.isEmpty) continue;

      final newNum = candidates[_random.nextInt(candidates.length)];
      grid[r][c] = newNum;
      shaded[r][c] = true;
      shadedCount++;
    }

    return grid;
  }

  bool _fillGrid(List<List<int>> grid, int size) {
    for (var row = 0; row < size; row++) {
      for (var col = 0; col < size; col++) {
        if (grid[row][col] == 0) {
          final numbers = List.generate(size, (i) => i + 1)..shuffle(_random);
          for (final num in numbers) {
            if (_isValid(grid, row, col, num, size)) {
              grid[row][col] = num;
              if (_fillGrid(grid, size)) return true;
              grid[row][col] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  bool _isValid(List<List<int>> grid, int row, int col, int num, int size) {
    for (var x = 0; x < size; x++) {
      if (grid[row][x] == num) return false;
    }
    for (var y = 0; y < size; y++) {
      if (grid[y][col] == num) return false;
    }
    return true;
  }

  bool _hasAdjacentTrue(List<List<bool>> grid, int row, int col, int size) {
    final dirs = [
      [0, 1],
      [0, -1],
      [1, 0],
      [-1, 0],
    ];
    for (final d in dirs) {
      final nr = row + d[0];
      final nc = col + d[1];
      if (nr >= 0 && nr < size && nc >= 0 && nc < size && grid[nr][nc]) {
        return true;
      }
    }
    return false;
  }
}
