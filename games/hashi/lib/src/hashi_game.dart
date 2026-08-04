import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'hashi_generator.dart';
import 'hashi_state.dart';

class HashiGame extends GameInstance {
  late HashiState _state;
  final HashiGenerator _generator = HashiGenerator();
  late List<List<int>> _values;
  late List<List<int>> _horizontalBridges;
  late List<List<int>> _verticalBridges;
  final int _rows;
  final int _cols;
  final int _islandCount;
  late List<_HashiIsland> _islands;
  int? _selectedRow;
  int? _selectedCol;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  HashiGame({required int rows, required int cols, required int islandCount})
    : _rows = rows,
      _cols = cols,
      _islandCount = islandCount;

  @override
  HashiState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _generate() {
    final grid = _generator.generatePuzzle(_rows, _cols, _islandCount);
    _values = grid.values;
    _islands = grid.islands
        .map((p) => _HashiIsland(row: p.r, col: p.c))
        .toList();
    _horizontalBridges = List.generate(_rows, (_) => List.filled(_cols, 0));
    _verticalBridges = List.generate(_rows, (_) => List.filled(_cols, 0));
  }

  @override
  void init() {
    _state = HashiState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      values: List.generate(_rows, (_) => List.filled(_cols, 0)),
      horizontalBridges: List.generate(_rows, (_) => List.filled(_cols, 0)),
      verticalBridges: List.generate(_rows, (_) => List.filled(_cols, 0)),
      rows: _rows,
      cols: _cols,
    );
    _generate();
    _accumulatedTime = Duration.zero;
    _selectedRow = null;
    _selectedCol = null;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _state = HashiState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      values: List.generate(_rows, (_) => List.filled(_cols, 0)),
      horizontalBridges: List.generate(_rows, (_) => List.filled(_cols, 0)),
      verticalBridges: List.generate(_rows, (_) => List.filled(_cols, 0)),
      rows: _rows,
      cols: _cols,
    );
    _generate();
    _accumulatedTime = Duration.zero;
    _selectedRow = null;
    _selectedCol = null;
    _startTime = DateTime.now();
    _updateState(GameStatus.playing);
  }

  @override
  void pause() {
    _tickElapsed();
    _pauseTime = DateTime.now();
    _updateState(GameStatus.paused);
  }

  @override
  void resume() {
    if (_pauseTime != null && _startTime != null) {
      _startTime = _startTime!.add(DateTime.now().difference(_pauseTime!));
    }
    _updateState(GameStatus.playing);
  }

  @override
  void dispose() {
    _stateController.close();
  }

  void onTap(int row, int col) {
    if (_state.status != GameStatus.playing) return;
    if (_values[row][col] == 0) {
      _selectedRow = null;
      _selectedCol = null;
      _updateState(GameStatus.playing);
      return;
    }

    if (_selectedRow == null) {
      _selectedRow = row;
      _selectedCol = col;
      _updateState(GameStatus.playing);
      return;
    }

    if (_selectedRow == row && _selectedCol == col) {
      _selectedRow = null;
      _selectedCol = null;
      _updateState(GameStatus.playing);
      return;
    }

    _tryConnectIslands(_selectedRow!, _selectedCol!, row, col);
    _selectedRow = null;
    _selectedCol = null;
    _tickElapsed();

    if (_isWin()) {
      _updateState(GameStatus.won);
    } else {
      _updateState(GameStatus.playing);
    }
  }

  void _tryConnectIslands(int r1, int c1, int r2, int c2) {
    if (r1 == r2) {
      final minC = c1 < c2 ? c1 : c2;
      final maxC = c1 > c2 ? c1 : c2;
      if (minC == maxC) return;

      for (var c = minC + 1; c < maxC; c++) {
        if (_values[r1][c] != 0) return;
      }

      final medC = (minC + maxC) ~/ 2;
      final current = _horizontalBridges[r1][medC];
      if (current >= 2) {
        _horizontalBridges[r1][medC] = 0;
      } else {
        _horizontalBridges[r1][medC] = current + 1;
      }
    } else if (c1 == c2) {
      final minR = r1 < r2 ? r1 : r2;
      final maxR = r1 > r2 ? r1 : r2;
      if (minR == maxR) return;

      for (var r = minR + 1; r < maxR; r++) {
        if (_values[r][c1] != 0) return;
      }

      final medR = (minR + maxR) ~/ 2;
      final current = _verticalBridges[medR][c1];
      if (current >= 2) {
        _verticalBridges[medR][c1] = 0;
      } else {
        _verticalBridges[medR][c1] = current + 1;
      }
    }
  }

  bool _isWin() {
    for (final island in _islands) {
      var bridgeCount = 0;
      final r = island.row;
      final c = island.col;

      if (c > 0 && _horizontalBridges[r][c - 1] > 0) {
        bridgeCount += _horizontalBridges[r][c - 1];
      }
      if (c < _cols - 1 && _horizontalBridges[r][c] > 0) {
        bridgeCount += _horizontalBridges[r][c];
      }
      if (r > 0 && _verticalBridges[r - 1][c] > 0) {
        bridgeCount += _verticalBridges[r - 1][c];
      }
      if (r < _rows - 1 && _verticalBridges[r][c] > 0) {
        bridgeCount += _verticalBridges[r][c];
      }

      if (bridgeCount != _values[r][c]) return false;
    }

    if (_islands.isEmpty) return false;
    return _allIslandsConnected();
  }

  bool _allIslandsConnected() {
    if (_islands.isEmpty) return true;
    final visited = <int>{};
    final queue = <int>[0];
    visited.add(0);

    while (queue.isNotEmpty) {
      final idx = queue.removeAt(0);
      final island = _islands[idx];

      for (var i = 0; i < _islands.length; i++) {
        if (visited.contains(i)) continue;
        final other = _islands[i];
        if (_islandsConnected(island, other)) {
          visited.add(i);
          queue.add(i);
        }
      }
    }

    return visited.length == _islands.length;
  }

  bool _islandsConnected(_HashiIsland a, _HashiIsland b) {
    if (a.row == b.row) {
      final minC = a.col < b.col ? a.col : b.col;
      final maxC = a.col > b.col ? a.col : b.col;
      for (var c = minC; c < maxC; c++) {
        if (_horizontalBridges[a.row][c] > 0) return true;
      }
      return false;
    }
    if (a.col == b.col) {
      final minR = a.row < b.row ? a.row : b.row;
      final maxR = a.row > b.row ? a.row : b.row;
      for (var r = minR; r < maxR; r++) {
        if (_verticalBridges[r][a.col] > 0) return true;
      }
      return false;
    }
    return false;
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  void _updateState(GameStatus status) {
    _state = HashiState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      values: _values.map((r) => List<int>.from(r)).toList(),
      horizontalBridges: _horizontalBridges
          .map((r) => List<int>.from(r))
          .toList(),
      verticalBridges: _verticalBridges.map((r) => List<int>.from(r)).toList(),
      rows: _rows,
      cols: _cols,
      selectedRow: _selectedRow,
      selectedCol: _selectedCol,
    );
    _stateController.add(_state);
  }

  int _calculateScore() {
    var correct = 0;
    var total = 0;
    for (final island in _islands) {
      final target = _values[island.row][island.col];
      var bridges = 0;
      final r = island.row;
      final c = island.col;

      if (c > 0) bridges += _horizontalBridges[r][c - 1];
      if (c < _cols - 1) bridges += _horizontalBridges[r][c];
      if (r > 0) bridges += _verticalBridges[r - 1][c];
      if (r < _rows - 1) bridges += _verticalBridges[r][c];

      if (bridges == target) correct++;
      total++;
    }
    if (total == 0) return 0;
    return ((correct / total) * 1000).round();
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'hashi',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'rows': _rows,
        'cols': _cols,
        'islandCount': _islandCount,
        'values': _values.map((r) => r.toList()).toList(),
        'horizontalBridges': _horizontalBridges.map((r) => r.toList()).toList(),
        'verticalBridges': _verticalBridges.map((r) => r.toList()).toList(),
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _values = (json['values'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _horizontalBridges = (json['horizontalBridges'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _verticalBridges = (json['verticalBridges'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _islands = [];
    for (var r = 0; r < _rows; r++) {
      for (var c = 0; c < _cols; c++) {
        if (_values[r][c] > 0) {
          _islands.add(_HashiIsland(row: r, col: c));
        }
      }
    }
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}

class _HashiIsland {
  final int row;
  final int col;
  _HashiIsland({required this.row, required this.col});
}
