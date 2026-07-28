import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import 'twenty_forty_eight_state.dart';

enum SwipeDirection { up, down, left, right }

class TwentyFortyEightGame extends GameInstance {
  final int _size;
  late List<List<int>> _grid;
  final Random _random = Random();

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;
  int _score = 0;

  TwentyFortyEightGame({int size = 4}) : _size = size;

  @override
  late TwentyFortyEightState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initGrid() {
    _grid = List.generate(_size, (_) => List.filled(_size, 0));
    _score = 0;
    _accumulatedTime = Duration.zero;
    _addRandomTile();
    _addRandomTile();
  }

  void _addRandomTile() {
    final empty = <Point<int>>[];
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        if (_grid[y][x] == 0) empty.add(Point(x, y));
      }
    }
    if (empty.isEmpty) return;
    final cell = empty[_random.nextInt(empty.length)];
    _grid[cell.y][cell.x] = _random.nextDouble() < 0.9 ? 2 : 4;
  }

  @override
  void init() {
    _initGrid();
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _initGrid();
    _startTime = DateTime.now();
    _updateState(GameStatus.playing);
  }

  @override
  void pause() {
    _pauseTime = DateTime.now();
    _updateElapsedTime();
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

  void swipe(SwipeDirection direction) {
    if (state.status != GameStatus.playing) return;

    final rotated = direction == SwipeDirection.up || direction == SwipeDirection.down;
    final reversed = direction == SwipeDirection.right || direction == SwipeDirection.down;

    List<List<int>> grid = _grid;
    if (rotated) grid = _rotateGrid(grid, !reversed);
    if (reversed) grid = grid.map((r) => r.reversed.toList()).toList();

    var moved = false;
    for (var y = 0; y < _size; y++) {
      var row = grid[y].where((v) => v != 0).toList();
      for (var i = 0; i < row.length - 1; i++) {
        if (row[i] == row[i + 1]) {
          row[i] *= 2;
          _score += row[i];
          row.removeAt(i + 1);
          row.add(0);
        }
      }
      row = row.where((v) => v != 0).toList();
      while (row.length < _size) {
        row.add(0);
      }
      if (!_listEquals(grid[y], row)) moved = true;
      grid[y] = row;
    }

    if (moved) {
      if (reversed) grid = grid.map((r) => r.reversed.toList()).toList();
      if (rotated) grid = _rotateGrid(grid, reversed);
      _grid = grid;
      _addRandomTile();
      _updateElapsedTime();
      _updateState(GameStatus.playing);

      if (_hasWon()) {
        _updateState(GameStatus.won);
      } else if (_isGameOver()) {
        _updateState(GameStatus.lost);
      }
    }
  }

  bool _hasWon() {
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        if (_grid[y][x] >= 2048) return true;
      }
    }
    return false;
  }

  bool _isGameOver() {
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        if (_grid[y][x] == 0) return false;
        if (x < _size - 1 && _grid[y][x] == _grid[y][x + 1]) return false;
        if (y < _size - 1 && _grid[y][x] == _grid[y + 1][x]) return false;
      }
    }
    return true;
  }

  List<List<int>> _rotateGrid(List<List<int>> grid, bool clockwise) {
    final newGrid = List.generate(_size, (_) => List.filled(_size, 0));
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        if (clockwise) {
          newGrid[x][_size - 1 - y] = grid[y][x];
        } else {
          newGrid[_size - 1 - x][y] = grid[y][x];
        }
      }
    }
    return newGrid;
  }

  bool _listEquals(List<int> a, List<int> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _updateElapsedTime() {
    final now = DateTime.now();
    final elapsed = _startTime != null
        ? _accumulatedTime + now.difference(_startTime!)
        : _accumulatedTime;
    _accumulatedTime = elapsed;
  }

  void _updateState(GameStatus status) {
    state = TwentyFortyEightState(
      status: status,
      score: _score,
      elapsedTime: _accumulatedTime,
      grid: _grid.map((r) => List<int>.from(r)).toList(),
      size: _size,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: '2048',
      version: 1,
      savedAt: DateTime.now(),
      data: state.toJson(),
    );
  }

  @override
  Future<void> load(SaveData data) async {
    _score = data.data['score'] as int;
    _grid = (data.data['grid'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _accumulatedTime = Duration(milliseconds: data.data['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
