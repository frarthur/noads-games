import 'dart:math';

class SlitherlinkGenerator {
  final Random _random = Random();

  SlitherlinkPuzzle generatePuzzle(int size) {
    final hEdges = List.generate(size + 1, (_) => List.filled(size, false));
    final vEdges = List.generate(size, (_) => List.filled(size + 1, false));
    final clues = List.generate(size, (_) => List.filled(size, -1));

    _generateRandomLoop(hEdges, vEdges, size);
    _computeClues(hEdges, vEdges, clues, size);
    _removeZeroClues(clues, size);

    return SlitherlinkPuzzle(
      horizontalEdges: hEdges,
      verticalEdges: vEdges,
      clues: clues,
      size: size,
    );
  }

  void _generateRandomLoop(
    List<List<bool>> hEdges,
    List<List<bool>> vEdges,
    int size,
  ) {
    final visited = List.generate(size + 1, (_) => List.filled(size + 1, false));
    final path = <List<int>>[];

    var r = _random.nextInt(size + 1);
    var c = _random.nextInt(size + 1);
    visited[r][c] = true;
    path.add([r, c]);

    while (true) {
      final neighbors = <List<int>>[];
      final edgeInfo = <List<int>>[];

      if (r > 0 && c < size) {
        neighbors.add([r - 1, c]);
        edgeInfo.add([0, r - 1, c]);
      }
      if (r < size && c < size) {
        neighbors.add([r + 1, c]);
        edgeInfo.add([0, r, c]);
      }
      if (c > 0 && r < size) {
        neighbors.add([r, c - 1]);
        edgeInfo.add([1, r, c - 1]);
      }
      if (c < size && r < size) {
        neighbors.add([r, c + 1]);
        edgeInfo.add([1, r, c]);
      }

      final unvisited = <int>[];
      for (var i = 0; i < neighbors.length; i++) {
        final nr = neighbors[i][0];
        final nc = neighbors[i][1];
        if (!visited[nr][nc]) {
          unvisited.add(i);
        }
      }

      if (unvisited.isEmpty) {
        if (path.length > 4) {
          final first = path.first;
          final dirs = [
            [0, 1],
            [0, -1],
            [1, 0],
            [-1, 0],
          ];
          for (final d in dirs) {
            final nr2 = first[0] + d[0];
            final nc2 = first[1] + d[1];
            if (nr2 == r && nc2 == c) {
              if (nr2 > first[0] || nr2 < first[0]) {
                final er = nr2 > first[0] ? first[0] : nr2;
                if (nc2 < size) {
                  vEdges[er][nc2] = true;
                }
              } else {
                final ec = nc2 > first[1] ? first[1] : nc2;
                if (nr2 < size + 1) {
                  hEdges[nr2][ec] = true;
                }
              }
              return;
            }
          }
        }
        return;
      }

      final chosen = unvisited[_random.nextInt(unvisited.length)];
      final ei = edgeInfo[chosen];
      final nr2 = neighbors[chosen][0];
      final nc2 = neighbors[chosen][1];

      if (ei[0] == 0) {
        hEdges[ei[1]][ei[2]] = true;
      } else {
        vEdges[ei[1]][ei[2]] = true;
      }

      visited[nr2][nc2] = true;
      path.add([nr2, nc2]);
      r = nr2;
      c = nc2;
    }
  }

  void _computeClues(
    List<List<bool>> hEdges,
    List<List<bool>> vEdges,
    List<List<int>> clues,
    int size,
  ) {
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        var count = 0;
        if (hEdges[r][c]) count++;
        if (hEdges[r + 1][c]) count++;
        if (vEdges[r][c]) count++;
        if (vEdges[r][c + 1]) count++;
        clues[r][c] = count;
      }
    }
  }

  void _removeZeroClues(List<List<int>> clues, int size) {
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (clues[r][c] == 0) {
          clues[r][c] = -1;
        }
      }
    }
  }
}

class SlitherlinkPuzzle {
  final List<List<bool>> horizontalEdges;
  final List<List<bool>> verticalEdges;
  final List<List<int>> clues;
  final int size;

  SlitherlinkPuzzle({
    required this.horizontalEdges,
    required this.verticalEdges,
    required this.clues,
    required this.size,
  });
}
