import 'dart:math';

class NonogramGenerator {
  final Random _random;

  NonogramGenerator({Random? random}) : _random = random ?? Random();

  List<List<int>> generateSolution(int size, double fillRatio) {
    for (var attempt = 0; attempt < 100; attempt++) {
      final grid = List.generate(size, (_) => List.filled(size, 0));
      var filled = 0;
      final target = (size * size * fillRatio).round();
      final positions = List.generate(size * size, (i) => i)..shuffle(_random);
      for (final pos in positions) {
        if (filled >= target) break;
        final row = pos ~/ size;
        final col = pos % size;
        grid[row][col] = 1;
        filled++;
      }
      if (_hasValidClues(grid)) return grid;
    }
    throw StateError('Could not generate a nonogram solution of size $size');
  }

  bool _hasValidClues(List<List<int>> grid) {
    final size = grid.length;
    for (var r = 0; r < size; r++) {
      final clues = _computeClues(grid[r]);
      if (clues.isEmpty) return false;
    }
    for (var c = 0; c < size; c++) {
      final col = List.generate(size, (r) => grid[r][c]);
      final clues = _computeClues(col);
      if (clues.isEmpty) return false;
    }
    return true;
  }

  List<int> _computeClues(List<int> line) {
    final clues = <int>[];
    var count = 0;
    for (final cell in line) {
      if (cell == 1) {
        count++;
      } else {
        if (count > 0) clues.add(count);
        count = 0;
      }
    }
    if (count > 0) clues.add(count);
    return clues;
  }

  List<List<int>> buildRowClues(List<List<int>> solution) {
    return solution.map((row) => _computeClues(row)).toList();
  }

  List<List<int>> buildColClues(List<List<int>> solution) {
    final size = solution.length;
    final colClues = <List<int>>[];
    for (var c = 0; c < size; c++) {
      final col = List.generate(size, (r) => solution[r][c]);
      colClues.add(_computeClues(col));
    }
    return colClues;
  }
}
