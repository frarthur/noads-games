import 'dart:math';

import 'kakuro_state.dart';

class KakuroGenerator {
  final Random _random = Random();

  KakuroPuzzle generatePuzzle(int rows, int cols) {
    final allCells = List.generate(rows, (_) => List.generate(cols, (_) => 0));
    _fillValidGrid(allCells, rows, cols);

    final clueCount = _clueCountForSize(rows);
    _addBlockCells(allCells, rows, cols, clueCount);

    final cells = _buildCells(allCells, rows, cols);

    return KakuroPuzzle(cells: cells, rows: rows, cols: cols);
  }

  int _clueCountForSize(int size) {
    if (size <= 4) return 2;
    if (size <= 6) return 4;
    if (size <= 8) return 6;
    return 8;
  }

  bool _fillValidGrid(List<List<int>> grid, int rows, int cols) {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (grid[r][c] == 0) {
          final numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9]..shuffle(_random);
          for (final num in numbers) {
            if (_isValid(grid, r, c, num, rows, cols)) {
              grid[r][c] = num;
              if (_fillValidGrid(grid, rows, cols)) return true;
              grid[r][c] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  bool _isValid(
    List<List<int>> grid,
    int r,
    int c,
    int num,
    int rows,
    int cols,
  ) {
    for (var x = 0; x < cols; x++) {
      if (x != c && grid[r][x] == num && grid[r][x] != 0) return false;
    }
    for (var y = 0; y < rows; y++) {
      if (y != r && grid[y][c] == num && grid[y][c] != 0) return false;
    }
    return true;
  }

  void _addBlockCells(List<List<int>> grid, int rows, int cols, int clueCount) {
    final positions = <List<int>>[];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        positions.add([r, c]);
      }
    }
    positions.shuffle(_random);

    var blocks = 0;
    for (final p in positions) {
      if (blocks >= clueCount) break;
      final r = p[0];
      final c = p[1];
      if (grid[r][c] == -1) continue;

      var hasNeighbor = false;
      if (r > 0 && grid[r - 1][c] != -1) hasNeighbor = true;
      if (c > 0 && grid[r][c - 1] != -1) hasNeighbor = true;
      if (r < rows - 1 && grid[r + 1][c] != -1) hasNeighbor = true;
      if (c < cols - 1 && grid[r][c + 1] != -1) hasNeighbor = true;
      if (!hasNeighbor) continue;

      final isEdge = r == 0 || r == rows - 1 || c == 0 || c == cols - 1;
      if (isEdge && blocks >= clueCount ~/ 2) continue;

      grid[r][c] = -1;
      blocks++;
    }
  }

  List<List<KakuroCell>> _buildCells(List<List<int>> grid, int rows, int cols) {
    final cells = List.generate(
      rows,
      (_) => List.generate(cols, (_) => KakuroCell()),
    );

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (grid[r][c] == -1) {
          cells[r][c] = KakuroCell(type: KakuroCellType.block);
        } else {
          cells[r][c] = KakuroCell(
            type: KakuroCellType.input,
            value: grid[r][c],
            given: false,
          );
        }
      }
    }

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (cells[r][c].type == KakuroCellType.block) {
          final hasRight =
              c + 1 < cols && cells[r][c + 1].type == KakuroCellType.input;
          final hasBelow =
              r + 1 < rows && cells[r + 1][c].type == KakuroCellType.input;

          if (hasRight || hasBelow) {
            var rowSum = 0;
            for (var cc = c + 1; cc < cols; cc++) {
              if (cells[r][cc].type == KakuroCellType.input) {
                rowSum += cells[r][cc].value;
              } else {
                break;
              }
            }

            var colSum = 0;
            for (var rr = r + 1; rr < rows; rr++) {
              if (cells[rr][c].type == KakuroCellType.input) {
                colSum += cells[rr][c].value;
              } else {
                break;
              }
            }

            cells[r][c] = KakuroCell(
              type: KakuroCellType.clue,
              rowSum: rowSum,
              colSum: colSum,
            );
          }
        }
      }
    }

    final givens = ((rows * cols) * 0.3).round().clamp(1, rows * cols);
    final inputPositions = <List<int>>[];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (cells[r][c].type == KakuroCellType.input) {
          inputPositions.add([r, c]);
        }
      }
    }
    inputPositions.shuffle(_random);
    var givenCount = 0;
    for (final p in inputPositions) {
      if (givenCount >= givens) break;
      final r = p[0];
      final c = p[1];
      final cell = cells[r][c];
      cells[r][c] = KakuroCell(type: cell.type, value: cell.value, given: true);
      givenCount++;
    }

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (cells[r][c].type == KakuroCellType.input && !cells[r][c].given) {
          final cell = cells[r][c];
          cells[r][c] = KakuroCell(type: cell.type, value: 0, given: false);
        }
      }
    }

    return cells;
  }
}

class KakuroPuzzle {
  final List<List<KakuroCell>> cells;
  final int rows;
  final int cols;

  KakuroPuzzle({required this.cells, required this.rows, required this.cols});
}
