import 'dart:math';

class SkyscrapersGenerator {
  final Random _random = Random();

  List<List<int>> generateSolution(int size) {
    final grid = List.generate(size, (_) => List.filled(size, 0));
    _fillGrid(grid, size);
    return grid;
  }

  bool _fillGrid(List<List<int>> grid, int size) {
    for (var row = 0; row < size; row++) {
      for (var col = 0; col < size; col++) {
        if (grid[row][col] == 0) {
          final numbers = List.generate(size, (i) => i + 1)..shuffle(_random);
          for (final num in numbers) {
            if (_isValidPlacement(grid, size, row, col, num)) {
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

  bool _isValidPlacement(
    List<List<int>> grid,
    int size,
    int row,
    int col,
    int num,
  ) {
    for (var x = 0; x < size; x++) {
      if (grid[row][x] == num) return false;
    }
    for (var y = 0; y < size; y++) {
      if (grid[y][col] == num) return false;
    }
    return true;
  }

  int _visibleCount(List<int> line) {
    var max = 0;
    var count = 0;
    for (final h in line) {
      if (h > max) {
        count++;
        max = h;
      }
    }
    return count;
  }

  List<int> computeTopClues(List<List<int>> grid, int size) {
    return List.generate(size, (col) {
      final line = List.generate(size, (row) => grid[row][col]);
      return _visibleCount(line);
    });
  }

  List<int> computeBottomClues(List<List<int>> grid, int size) {
    return List.generate(size, (col) {
      final line = List.generate(size, (row) => grid[size - 1 - row][col]);
      return _visibleCount(line);
    });
  }

  List<int> computeLeftClues(List<List<int>> grid, int size) {
    return List.generate(size, (row) => _visibleCount(grid[row]));
  }

  List<int> computeRightClues(List<List<int>> grid, int size) {
    return List.generate(
      size,
      (row) => _visibleCount(grid[row].reversed.toList()),
    );
  }

  (List<List<int?>>, List<List<bool>>) generatePuzzle(
    List<List<int>> solution,
    List<int> topClues,
    List<int> bottomClues,
    List<int> leftClues,
    List<int> rightClues,
    int size,
    int cluesToKeep,
  ) {
    final puzzle = List<List<int?>>.generate(
      size,
      (r) => List<int?>.generate(size, (c) => solution[r][c]),
    );
    final givenCells = List.generate(size, (_) => List.filled(size, true));

    final positions = List.generate(size * size, (i) => i);
    positions.shuffle(_random);

    var givenCount = size * size;

    for (final pos in positions) {
      if (givenCount <= cluesToKeep) break;

      final row = pos ~/ size;
      final col = pos % size;
      final oldValue = puzzle[row][col];
      puzzle[row][col] = null;
      givenCells[row][col] = false;
      givenCount--;

      if (_countSolutions(
            puzzle,
            givenCells,
            topClues,
            bottomClues,
            leftClues,
            rightClues,
            size,
          ) !=
          1) {
        puzzle[row][col] = oldValue;
        givenCells[row][col] = true;
        givenCount++;
      }
    }

    return (puzzle, givenCells);
  }

  int _countSolutions(
    List<List<int?>> puzzle,
    List<List<bool>> givenCells,
    List<int> topClues,
    List<int> bottomClues,
    List<int> leftClues,
    List<int> rightClues,
    int size,
  ) {
    final working = List.generate(size, (r) {
      return List<int>.generate(size, (c) => puzzle[r][c] ?? 0);
    });
    return _solveAndCount(
      working,
      givenCells,
      topClues,
      bottomClues,
      leftClues,
      rightClues,
      size,
      0,
      0,
    );
  }

  int _solveAndCount(
    List<List<int>> grid,
    List<List<bool>> givenCells,
    List<int> topClues,
    List<int> bottomClues,
    List<int> leftClues,
    List<int> rightClues,
    int size,
    int row,
    int col,
  ) {
    if (row == size) return 1;
    if (col == size) {
      return _solveAndCount(
        grid,
        givenCells,
        topClues,
        bottomClues,
        leftClues,
        rightClues,
        size,
        row + 1,
        0,
      );
    }

    if (givenCells[row][col]) {
      return _solveAndCount(
        grid,
        givenCells,
        topClues,
        bottomClues,
        leftClues,
        rightClues,
        size,
        row,
        col + 1,
      );
    }

    var count = 0;
    for (var num = 1; num <= size; num++) {
      if (_canPlace(grid, size, row, col, num)) {
        grid[row][col] = num;

        if (col == size - 1) {
          final line = grid[row];
          if (_visibleCount(line) != leftClues[row] ||
              _visibleCount(line.reversed.toList()) != rightClues[row]) {
            grid[row][col] = 0;
            continue;
          }
        }

        if (row == size - 1) {
          final line = List.generate(size, (r) => grid[r][col]);
          if (_visibleCount(line) != topClues[col] ||
              _visibleCount(line.reversed.toList()) != bottomClues[col]) {
            grid[row][col] = 0;
            continue;
          }
        }

        count += _solveAndCount(
          grid,
          givenCells,
          topClues,
          bottomClues,
          leftClues,
          rightClues,
          size,
          row,
          col + 1,
        );
        grid[row][col] = 0;
        if (count > 1) return count;
      }
    }
    return count;
  }

  bool _canPlace(List<List<int>> grid, int size, int row, int col, int num) {
    for (var i = 0; i < size; i++) {
      if (grid[row][i] == num) return false;
      if (grid[i][col] == num) return false;
    }
    return true;
  }
}
