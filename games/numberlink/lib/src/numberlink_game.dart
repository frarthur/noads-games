import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'numberlink_generator.dart';
import 'numberlink_state.dart';

class NumberlinkGame extends GameInstance {
  late NumberlinkState _state;
  final NumberlinkGenerator _generator = NumberlinkGenerator();
  late List<List<int>> _puzzle;
  late List<List<int>> _userGrid;
  final int _size;
  final int _pairs;
  int _selectedPair = 0;
  int _lastRow = -1;
  int _lastCol = -1;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  NumberlinkGame({required int size, required int pairs})
    : _size = size,
      _pairs = pairs;

  @override
  NumberlinkState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _generate() {
    _puzzle = _generator.generatePuzzle(_size, _pairs);
    _userGrid = _puzzle.map((r) => List<int>.from(r)).toList();
    _selectedPair = 0;
    _lastRow = -1;
    _lastCol = -1;
  }

  @override
  void init() {
    _state = NumberlinkState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(_size, (_) => List.filled(_size, 0)),
      userGrid: List.generate(_size, (_) => List.filled(_size, 0)),
      size: _size,
      pairs: _pairs,
    );
    _generate();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _state = NumberlinkState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(_size, (_) => List.filled(_size, 0)),
      userGrid: List.generate(_size, (_) => List.filled(_size, 0)),
      size: _size,
      pairs: _pairs,
    );
    _generate();
    _accumulatedTime = Duration.zero;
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

  void tapCell(int row, int col) {
    if (_state.status != GameStatus.playing) return;
    final cell = _userGrid[row][col];
    final puzzleCell = _puzzle[row][col];

    if (puzzleCell > 0) {
      if (_selectedPair == 0) {
        _selectedPair = puzzleCell;
        _lastRow = row;
        _lastCol = col;
      } else if (_selectedPair == puzzleCell) {
        if (_lastRow >= 0 && _isAdjacent(row, col, _lastRow, _lastCol)) {
          _userGrid[row][col] = -_selectedPair;
          _lastRow = row;
          _lastCol = col;
          _selectedPair = 0;
        } else {
          _selectedPair = 0;
        }
      } else {
        _selectedPair = puzzleCell;
        _lastRow = row;
        _lastCol = col;
      }
    } else if (cell == 0 && _selectedPair > 0) {
      if (_lastRow >= 0 && _isAdjacent(row, col, _lastRow, _lastCol)) {
        _userGrid[row][col] = -_selectedPair;
        _lastRow = row;
        _lastCol = col;
      }
    } else if (cell < 0 && cell == -_selectedPair) {
      _removePathFrom(row, col);
    }

    _tickElapsed();
    _updateState(GameStatus.playing);

    if (_isComplete()) {
      _updateState(GameStatus.won);
    }
  }

  void _removePathFrom(int row, int col) {
    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        if (_userGrid[r][c] == -_selectedPair && _puzzle[r][c] == 0) {
          _userGrid[r][c] = 0;
        }
      }
    }
    _lastRow = -1;
    _lastCol = -1;
    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        if (_puzzle[r][c] == _selectedPair) {
          _lastRow = r;
          _lastCol = c;
          break;
        }
      }
      if (_lastRow >= 0) break;
    }
  }

  bool _isAdjacent(int r1, int c1, int r2, int c2) {
    return (r1 - r2).abs() + (c1 - c2).abs() == 1;
  }

  bool _isComplete() {
    for (var p = 1; p <= _pairs; p++) {
      var count = 0;
      for (var r = 0; r < _size; r++) {
        for (var c = 0; c < _size; c++) {
          if (_userGrid[r][c] == p || _userGrid[r][c] == -p) {
            count++;
          }
        }
      }
      if (count < 2) return false;
      if (!_pairFullyConnected(p)) return false;
    }
    return true;
  }

  bool _pairFullyConnected(int pair) {
    int? startR, startC;
    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        if (_userGrid[r][c] == pair) {
          startR = r;
          startC = c;
          break;
        }
      }
      if (startR != null) break;
    }
    if (startR == null) return false;

    final visited = List.generate(_size, (_) => List.filled(_size, false));
    final stack = <List<int>>[];
    stack.add([startR, startC!]);
    visited[startR][startC] = true;

    var pathCount = 0;
    while (stack.isNotEmpty) {
      final p = stack.removeLast();
      final r = p[0];
      final c = p[1];
      final cell = _userGrid[r][c];
      if (cell == pair || cell == -pair) {
        pathCount++;
      }
      final dirs = [
        [0, 1],
        [0, -1],
        [1, 0],
        [-1, 0],
      ];
      for (final d in dirs) {
        final nr = r + d[0];
        final nc = c + d[1];
        if (nr < 0 || nr >= _size || nc < 0 || nc >= _size) continue;
        if (visited[nr][nc]) continue;
        final nc2 = _userGrid[nr][nc];
        if (nc2 == pair || nc2 == -pair) {
          visited[nr][nc] = true;
          stack.add([nr, nc]);
        }
      }
    }
    return pathCount >= 2;
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  void _updateState(GameStatus status) {
    _state = NumberlinkState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      puzzle: _puzzle.map((r) => List<int>.from(r)).toList(),
      userGrid: _userGrid.map((r) => List<int>.from(r)).toList(),
      selectedPair: _selectedPair,
      size: _size,
      pairs: _pairs,
    );
    _stateController.add(_state);
  }

  int _calculateScore() {
    var filled = 0;
    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        if (_userGrid[r][c] != 0) filled++;
      }
    }
    return filled;
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'numberlink',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'size': _size,
        'puzzle': _puzzle.map((r) => r.map((c) => c).toList()).toList(),
        'userGrid': _userGrid.map((r) => r.map((c) => c).toList()).toList(),
        'pairs': _pairs,
        'selectedPair': _selectedPair,
        'lastRow': _lastRow,
        'lastCol': _lastCol,
        'elapsedMs': _accumulatedTime.inMilliseconds,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _puzzle = (json['puzzle'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _userGrid = (json['userGrid'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _selectedPair = json['selectedPair'] as int;
    _lastRow = json['lastRow'] as int;
    _lastCol = json['lastCol'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
