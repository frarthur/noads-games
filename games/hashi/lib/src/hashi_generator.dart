import 'dart:math';

class HashiGenerator {
  final Random _random = Random();

  IslandGrid generatePuzzle(int rows, int cols, int islandCount) {
    final values = List.generate(rows, (_) => List.filled(cols, 0));
    final positions = <HashiPoint>[];
    final attempts = islandCount * 20;
    var placed = 0;

    for (var i = 0; i < attempts && placed < islandCount; i++) {
      final r = _random.nextInt(rows);
      final c = _random.nextInt(cols);
      if (values[r][c] != 0) continue;

      var valid = true;
      for (final p in positions) {
        final dr = (r - p.r).abs();
        final dc = (c - p.c).abs();
        if (dr + dc <= 1) {
          valid = false;
          break;
        }
      }
      if (!valid) continue;

      values[r][c] = 1;
      positions.add(HashiPoint(r, c));
      placed++;
    }

    if (positions.isEmpty) {
      return IslandGrid(
        values: values,
        rows: rows,
        cols: cols,
        islands: positions,
      );
    }

    for (final p in positions) {
      final degree = _countConnectable(p, positions, rows, cols);
      final maxBridges = (degree * 2).clamp(1, 8);
      var value = _random.nextInt(maxBridges) + 1;
      if (degree == 1) {
        value = _nextOddOrEven(_random, 3, 2);
      }
      values[p.r][p.c] = value;
    }

    return IslandGrid(
      values: values,
      rows: rows,
      cols: cols,
      islands: positions,
    );
  }

  int _countConnectable(
    HashiPoint p,
    List<HashiPoint> islands,
    int rows,
    int cols,
  ) {
    var count = 0;
    for (final other in islands) {
      if (p == other) continue;
      if (_canConnect(p, other, islands)) count++;
    }
    return count;
  }

  bool _canConnect(HashiPoint a, HashiPoint b, List<HashiPoint> islands) {
    if (a.r != b.r && a.c != b.c) return false;
    if (a.r == b.r) {
      final minC = a.c < b.c ? a.c : b.c;
      final maxC = a.c > b.c ? a.c : b.c;
      for (final p in islands) {
        if (p.r == a.r && p.c > minC && p.c < maxC) return false;
      }
    } else {
      final minR = a.r < b.r ? a.r : b.r;
      final maxR = a.r > b.r ? a.r : b.r;
      for (final p in islands) {
        if (p.c == a.c && p.r > minR && p.r < maxR) return false;
      }
    }
    return true;
  }

  int _nextOddOrEven(Random rng, int min, int step) {
    final count = ((8 - min) ~/ step) + 1;
    final idx = rng.nextInt(count);
    var v = min + idx * step;
    if (v > 8) v = 8;
    return v;
  }
}

class HashiPoint {
  final int r;
  final int c;
  HashiPoint(this.r, this.c);
}

class IslandGrid {
  final List<List<int>> values;
  final int rows;
  final int cols;
  final List<HashiPoint> islands;
  IslandGrid({
    required this.values,
    required this.rows,
    required this.cols,
    required this.islands,
  });
}
