import 'dart:math';
import 'dart:collection';

class NumberlinkGenerator {
  final Random _random;

  NumberlinkGenerator({Random? random}) : _random = random ?? Random();

  List<List<int>> generatePuzzle(int size, int pairs) {
    for (var attempt = 0; attempt < 500; attempt++) {
      final grid = List.generate(size, (_) => List.filled(size, 0));
      final occupied = List.generate(size, (_) => List.filled(size, false));

      final positions = List.generate(size * size, (i) => i)..shuffle(_random);
      final endpoints = <List<int>>[];
      var pi = 0;

      for (var p = 1; p <= pairs; p++) {
        var placed = 0;
        while (pi < positions.length && placed < 2) {
          final r = positions[pi] ~/ size;
          final c = positions[pi] % size;
          pi++;
          if (occupied[r][c]) continue;
          occupied[r][c] = true;
          grid[r][c] = p;
          endpoints.add([r, c, p]);
          placed++;
        }
        if (placed < 2) return _fallbackSimple(size, pairs);
      }

      final pairEndpoints = <int, List<List<int>>>{};
      for (final ep in endpoints) {
        pairEndpoints.putIfAbsent(ep[2], () => []);
        pairEndpoints[ep[2]]!.add([ep[0], ep[1]]);
      }

      var allConnected = true;
      for (var p = 1; p <= pairs && allConnected; p++) {
        final eps = pairEndpoints[p]!;
        final path = _findPath(grid, size, eps[0], eps[1]);
        if (path.isEmpty) {
          allConnected = false;
        } else {
          for (final cell in path) {
            final r = cell[0];
            final c = cell[1];
            if (grid[r][c] == 0) {
              grid[r][c] = p;
              occupied[r][c] = true;
            }
          }
        }
      }

      if (allConnected) return grid;
    }
    return _fallbackSimple(size, pairs);
  }

  List<List<int>> _findPath(
    List<List<int>> grid,
    int size,
    List<int> start,
    List<int> end,
  ) {
    const dirs = [Point(0, 1), Point(0, -1), Point(1, 0), Point(-1, 0)];

    final visited = List.generate(size, (_) => List.filled(size, false));
    final prev = List.generate(size, (_) => List.filled(size, -1));

    final queue = Queue<Point<int>>();
    queue.add(Point(start[0], start[1]));
    visited[start[0]][start[1]] = true;

    while (queue.isNotEmpty) {
      final p = queue.removeFirst();
      for (var di = 0; di < 4; di++) {
        final nr = p.x + dirs[di].x;
        final nc = p.y + dirs[di].y;
        if (nr < 0 || nr >= size || nc < 0 || nc >= size) continue;
        if (visited[nr][nc]) continue;

        final cell = grid[nr][nc];
        if (nr == end[0] && nc == end[1]) {
          final path = <List<int>>[];
          var cr = start[0];
          var cc = start[1];
          while (cr != p.x || cc != p.y) {
            path.add([cr, cc]);
            final prevDir = prev[cr][cc];
            cr += dirs[prevDir].x;
            cc += dirs[prevDir].y;
          }
          path.add([p.x, p.y]);
          path.add([nr, nc]);
          return path;
        }
        if (cell == 0) {
          visited[nr][nc] = true;
          prev[nr][nc] = di;
          queue.add(Point(nr, nc));
        }
      }
    }
    return [];
  }

  List<List<int>> _fallbackSimple(int size, int pairs) {
    final grid = List.generate(size, (_) => List.filled(size, 0));
    final used = <int>{};
    final rnd = _random;

    for (var p = 1; p <= pairs && used.length < size * size - 1; p++) {
      for (var attempt = 0; attempt < 200; attempt++) {
        final r = rnd.nextInt(size);
        final c = rnd.nextInt(size - 1);
        final idx1 = r * size + c;
        final idx2 = r * size + c + 1;
        if (used.contains(idx1) || used.contains(idx2)) continue;
        grid[r][c] = p;
        grid[r][c + 1] = p;
        used.add(idx1);
        used.add(idx2);
        break;
      }
    }
    return grid;
  }
}
