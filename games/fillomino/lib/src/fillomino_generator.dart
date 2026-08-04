import 'dart:math';

class FillominoGenerator {
  final Random _random;

  FillominoGenerator({Random? random}) : _random = random ?? Random();

  static const _directions = [
    [0, -1],
    [0, 1],
    [-1, 0],
    [1, 0],
  ];

  List<List<int>> generateSolution(int size) {
    for (var attempt = 0; attempt < 500; attempt++) {
      final grid = List.generate(size, (_) => List.filled(size, 0));
      final values = _shuffledValues(size * size);
      if (_fillGrid(grid, values, 0)) return grid;
    }
    throw StateError('Could not generate a Fillomino solution of size $size');
  }

  List<int> _shuffledValues(int max) {
    final vals = <int>[];
    var remaining = max;
    while (remaining > 0) {
      final maxSize = remaining > 9 ? 9 : remaining;
      final s = _random.nextInt(maxSize) + 1;
      vals.add(s);
      remaining -= s;
    }
    vals.shuffle(_random);
    return vals;
  }

  bool _fillGrid(List<List<int>> grid, List<int> values, int idx) {
    if (idx >= values.length) return isValidSolution(grid);
    final size = grid.length;
    final value = values[idx];

    final empty = <int>[];
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (grid[r][c] == 0) empty.add(r * size + c);
      }
    }
    empty.shuffle(_random);

    for (final pos in empty) {
      final row = pos ~/ size;
      final col = pos % size;
      if (grid[row][col] != 0) continue;

      final region = _growExact(grid, row, col, value);
      if (region != null) {
        for (final cell in region) {
          grid[cell.row][cell.col] = value;
        }
        if (!_hasAdjacentSameValue(grid, value)) {
          if (_fillGrid(grid, values, idx + 1)) return true;
        }
        for (final cell in region) {
          grid[cell.row][cell.col] = 0;
        }
      }
    }
    return idx >= values.length && isValidSolution(grid);
  }

  List<Cell>? _growExact(
    List<List<int>> grid,
    int startRow,
    int startCol,
    int targetSize,
  ) {
    final size = grid.length;
    if (targetSize == 1) return [Cell(startRow, startCol)];

    final region = <Cell>[Cell(startRow, startCol)];
    final frontier = <Cell>[Cell(startRow, startCol)];
    final inRegion = <int>{startRow * size + startCol};

    while (region.length < targetSize && frontier.isNotEmpty) {
      frontier.shuffle(_random);
      final current = frontier.removeLast();
      final dirs = List<int>.generate(4, (i) => i)..shuffle(_random);

      for (final di in dirs) {
        final d = _directions[di];
        final nr = current.row + d[0];
        final nc = current.col + d[1];
        final key = nr * size + nc;
        if (nr >= 0 &&
            nr < size &&
            nc >= 0 &&
            nc < size &&
            grid[nr][nc] == 0 &&
            !inRegion.contains(key)) {
          inRegion.add(key);
          final newCell = Cell(nr, nc);
          region.add(newCell);
          frontier.add(newCell);
          if (region.length == targetSize) return region;
        }
      }
    }
    return null;
  }

  bool _hasAdjacentSameValue(List<List<int>> grid, int value) {
    final regions = findAllRegions(grid);
    final sameValueRegions = regions.where((r) => r.value == value).toList();
    for (var i = 0; i < sameValueRegions.length; i++) {
      for (var j = i + 1; j < sameValueRegions.length; j++) {
        if (_areRegionsAdjacent(sameValueRegions[i], sameValueRegions[j])) {
          return true;
        }
      }
    }
    return false;
  }

  List<Region> findAllRegions(List<List<int>> grid) {
    final size = grid.length;
    final visited = List.generate(size, (_) => List.filled(size, false));
    final regions = <Region>[];

    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (visited[r][c] || grid[r][c] == 0) continue;
        final value = grid[r][c];
        final cells = <Cell>[];
        final stack = <Cell>[Cell(r, c)];
        visited[r][c] = true;
        while (stack.isNotEmpty) {
          final cell = stack.removeLast();
          cells.add(cell);
          for (final d in _directions) {
            final nr = cell.row + d[0];
            final nc = cell.col + d[1];
            if (nr >= 0 &&
                nr < size &&
                nc >= 0 &&
                nc < size &&
                !visited[nr][nc] &&
                grid[nr][nc] == value) {
              visited[nr][nc] = true;
              stack.add(Cell(nr, nc));
            }
          }
        }
        regions.add(Region(value, cells));
      }
    }
    return regions;
  }

  bool _areRegionsAdjacent(Region a, Region b) {
    for (final ca in a.cells) {
      for (final cb in b.cells) {
        final dr = (ca.row - cb.row).abs();
        final dc = (ca.col - cb.col).abs();
        if ((dr == 1 && dc == 0) || (dr == 0 && dc == 1)) {
          return true;
        }
      }
    }
    return false;
  }

  bool isValidSolution(List<List<int>> grid) {
    final size = grid.length;
    if (size < 2) return false;
    for (final row in grid) {
      if (row.length != size) return false;
      for (final cell in row) {
        if (cell <= 0) return false;
      }
    }
    final regions = findAllRegions(grid);
    for (final region in regions) {
      if (region.value != region.cells.length) return false;
    }
    for (var i = 0; i < regions.length; i++) {
      for (var j = i + 1; j < regions.length; j++) {
        if (regions[i].value == regions[j].value &&
            _areRegionsAdjacent(regions[i], regions[j])) {
          return false;
        }
      }
    }
    return true;
  }

  List<List<int?>> generatePuzzle(List<List<int>> solution, int numGiven) {
    final size = solution.length;
    final puzzle = solution
        .map((r) => r.map((v) => v as int?).toList())
        .toList();

    final regions = findAllRegions(solution);
    final givenSet = <int>{};
    for (final region in regions) {
      givenSet.add(region.cells.first.row * size + region.cells.first.col);
    }
    final extraNeeded = (numGiven - givenSet.length).clamp(0, size * size);
    if (extraNeeded > 0) {
      final remaining = List.generate(size * size, (i) => i)
        ..removeWhere((idx) => givenSet.contains(idx))
        ..shuffle(_random);
      givenSet.addAll(remaining.take(extraNeeded));
    }
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (!givenSet.contains(r * size + c)) {
          puzzle[r][c] = null;
        }
      }
    }
    return puzzle;
  }
}

class Cell {
  final int row;
  final int col;
  const Cell(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      other is Cell && row == other.row && col == other.col;

  @override
  int get hashCode => row * 1000 + col;
}

class Region {
  final int value;
  final List<Cell> cells;
  const Region(this.value, this.cells);
}
