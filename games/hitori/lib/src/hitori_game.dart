import 'dart:async';
import 'dart:collection';

import 'package:game_engine/game_engine.dart';

import 'hitori_generator.dart';
import 'hitori_state.dart';

class HitoriGame extends GameInstance {
  late HitoriState _state;
  final HitoriGenerator _generator = HitoriGenerator();
  late List<List<int>> _puzzle;
  late List<List<bool>> _shaded;
  final int _size;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  HitoriGame({required int size}) : _size = size;

  @override
  HitoriState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _generate() {
    _puzzle = _generator.generatePuzzle(_size);
    _shaded = List.generate(_size, (_) => List.filled(_size, false));
  }

  @override
  void init() {
    _state = HitoriState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(_size, (_) => List.filled(_size, 0)),
      shaded: List.generate(_size, (_) => List.filled(_size, false)),
      size: _size,
    );
    _generate();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _state = HitoriState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(_size, (_) => List.filled(_size, 0)),
      shaded: List.generate(_size, (_) => List.filled(_size, false)),
      size: _size,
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

    if (_shaded[row][col]) {
      _shaded[row][col] = false;
    } else {
      if (_hasAdjacentShaded(row, col)) return;
      _shaded[row][col] = true;
    }

    _tickElapsed();
    _updateState(GameStatus.playing);

    if (_isWin()) {
      _updateState(GameStatus.won);
    }
  }

  bool _hasAdjacentShaded(int row, int col) {
    final dirs = [
      [0, 1],
      [0, -1],
      [1, 0],
      [-1, 0],
    ];
    for (final d in dirs) {
      final nr = row + d[0];
      final nc = col + d[1];
      if (nr >= 0 && nr < _size && nc >= 0 && nc < _size && _shaded[nr][nc]) {
        return true;
      }
    }
    return false;
  }

  bool _isWin() {
    for (var i = 0; i < _size; i++) {
      if (!_rowUniqueWhite(i)) return false;
      if (!_colUniqueWhite(i)) return false;
    }
    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        if (_shaded[r][c] && _hasAdjacentShaded(r, c)) return false;
      }
    }
    if (!_whiteCellsConnected()) return false;
    return true;
  }

  bool _rowUniqueWhite(int row) {
    final seen = <int>{};
    for (var c = 0; c < _size; c++) {
      if (_shaded[row][c]) continue;
      final num = _puzzle[row][c];
      if (seen.contains(num)) return false;
      seen.add(num);
    }
    return true;
  }

  bool _colUniqueWhite(int col) {
    final seen = <int>{};
    for (var r = 0; r < _size; r++) {
      if (_shaded[r][col]) continue;
      final num = _puzzle[r][col];
      if (seen.contains(num)) return false;
      seen.add(num);
    }
    return true;
  }

  bool _whiteCellsConnected() {
    var startR = -1;
    var startC = -1;
    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        if (!_shaded[r][c]) {
          startR = r;
          startC = c;
          break;
        }
      }
      if (startR >= 0) break;
    }
    if (startR < 0) return true;

    final visited = List.generate(_size, (_) => List.filled(_size, false));
    final queue = Queue<List<int>>();
    queue.add([startR, startC]);
    visited[startR][startC] = true;

    final dirs = [
      [0, 1],
      [0, -1],
      [1, 0],
      [-1, 0],
    ];
    while (queue.isNotEmpty) {
      final p = queue.removeFirst();
      final r = p[0];
      final c = p[1];
      for (final d in dirs) {
        final nr = r + d[0];
        final nc = c + d[1];
        if (nr < 0 || nr >= _size || nc < 0 || nc >= _size) continue;
        if (visited[nr][nc]) continue;
        if (_shaded[nr][nc]) continue;
        visited[nr][nc] = true;
        queue.add([nr, nc]);
      }
    }

    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        if (!_shaded[r][c] && !visited[r][c]) return false;
      }
    }
    return true;
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  void _updateState(GameStatus status) {
    _state = HitoriState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      puzzle: _puzzle.map((r) => List<int>.from(r)).toList(),
      shaded: _shaded.map((r) => List<bool>.from(r)).toList(),
      size: _size,
    );
    _stateController.add(_state);
  }

  int _calculateScore() {
    var shadedCount = 0;
    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        if (_shaded[r][c]) shadedCount++;
      }
    }
    final total = _size * _size;
    return ((shadedCount / total) * 1000).round();
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'hitori',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'size': _size,
        'puzzle': _puzzle.map((r) => r.map((c) => c).toList()).toList(),
        'shaded': _shaded.map((r) => r.map((c) => c).toList()).toList(),
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _puzzle = (json['puzzle'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _shaded = (json['shaded'] as List)
        .map((r) => (r as List).cast<bool>())
        .toList();
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
