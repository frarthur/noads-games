import 'dart:async';
import 'dart:collection';

import 'package:game_engine/game_engine.dart';

import 'slitherlink_generator.dart';
import 'slitherlink_state.dart';

class SlitherlinkGame extends GameInstance {
  late SlitherlinkState _state;
  final SlitherlinkGenerator _generator = SlitherlinkGenerator();
  late List<List<bool>> _horizontalEdges;
  late List<List<bool>> _verticalEdges;
  late List<List<int>> _clues;
  final int _size;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  SlitherlinkGame({required int size}) : _size = size;

  @override
  SlitherlinkState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _generate() {
    _horizontalEdges = List.generate(
      _size + 1,
      (_) => List.filled(_size, false),
    );
    _verticalEdges = List.generate(_size, (_) => List.filled(_size + 1, false));
    _clues = List.generate(_size, (_) => List.filled(_size, -1));
    final puzzle = _generator.generatePuzzle(_size);
    _clues = puzzle.clues;
  }

  @override
  void init() {
    _state = SlitherlinkState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      horizontalEdges: List.generate(
        _size + 1,
        (_) => List.filled(_size, false),
      ),
      verticalEdges: List.generate(_size, (_) => List.filled(_size + 1, false)),
      clues: List.generate(_size, (_) => List.filled(_size, -1)),
      size: _size,
    );
    _generate();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _state = SlitherlinkState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      horizontalEdges: List.generate(
        _size + 1,
        (_) => List.filled(_size, false),
      ),
      verticalEdges: List.generate(_size, (_) => List.filled(_size + 1, false)),
      clues: List.generate(_size, (_) => List.filled(_size, -1)),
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

  void tapHorizontalEdge(int row, int col) {
    if (_state.status != GameStatus.playing) return;
    if (row < 0 || row > _size || col < 0 || col >= _size) return;
    _horizontalEdges[row][col] = !_horizontalEdges[row][col];
    _tickElapsed();

    if (_isWin()) {
      _updateState(GameStatus.won);
    } else {
      _updateState(GameStatus.playing);
    }
  }

  void tapVerticalEdge(int row, int col) {
    if (_state.status != GameStatus.playing) return;
    if (row < 0 || row >= _size || col < 0 || col > _size) return;
    _verticalEdges[row][col] = !_verticalEdges[row][col];
    _tickElapsed();

    if (_isWin()) {
      _updateState(GameStatus.won);
    } else {
      _updateState(GameStatus.playing);
    }
  }

  bool _isWin() {
    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        if (_clues[r][c] < 0) continue;
        var count = 0;
        if (_horizontalEdges[r][c]) count++;
        if (_horizontalEdges[r + 1][c]) count++;
        if (_verticalEdges[r][c]) count++;
        if (_verticalEdges[r][c + 1]) count++;
        if (count != _clues[r][c]) return false;
      }
    }

    if (!_isSingleLoop()) return false;

    return true;
  }

  bool _isSingleLoop() {
    final visited = <int>{};
    final dotRows = _size + 1;
    final dotCols = _size + 1;

    var startR = -1;
    var startC = -1;
    for (var r = 0; r < dotRows && startR < 0; r++) {
      for (var c = 0; c < dotCols; c++) {
        if (_degree(r, c) > 0) {
          startR = r;
          startC = c;
          break;
        }
      }
    }
    if (startR < 0) return false;

    final queue = Queue<List<int>>();
    queue.add([startR, startC]);
    visited.add(startR * dotCols + startC);

    while (queue.isNotEmpty) {
      final pos = queue.removeFirst();
      final r = pos[0];
      final c = pos[1];

      final neighbors = _connectedDots(r, c);
      for (final n in neighbors) {
        final key = n[0] * dotCols + n[1];
        if (!visited.contains(key)) {
          visited.add(key);
          queue.add(n);
        }
      }
    }

    for (var r = 0; r < dotRows; r++) {
      for (var c = 0; c < dotCols; c++) {
        if (_degree(r, c) > 0 && !visited.contains(r * dotCols + c)) {
          return false;
        }
      }
    }

    for (var r = 0; r < dotRows; r++) {
      for (var c = 0; c < dotCols; c++) {
        if (_degree(r, c) != 0 && _degree(r, c) != 2) return false;
      }
    }

    return true;
  }

  int _degree(int r, int c) {
    var d = 0;
    if (r > 0 && _verticalEdges[r - 1][c]) d++;
    if (r < _size && _verticalEdges[r][c]) d++;
    if (c > 0 && _horizontalEdges[r][c - 1]) d++;
    if (c < _size && _horizontalEdges[r][c]) d++;
    return d;
  }

  List<List<int>> _connectedDots(int r, int c) {
    final result = <List<int>>[];
    if (r > 0 && _verticalEdges[r - 1][c]) result.add([r - 1, c]);
    if (r < _size && _verticalEdges[r][c]) result.add([r + 1, c]);
    if (c > 0 && _horizontalEdges[r][c - 1]) result.add([r, c - 1]);
    if (c < _size && _horizontalEdges[r][c]) result.add([r, c + 1]);
    return result;
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  void _updateState(GameStatus status) {
    _state = SlitherlinkState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      horizontalEdges: _horizontalEdges.map((r) => List<bool>.from(r)).toList(),
      verticalEdges: _verticalEdges.map((r) => List<bool>.from(r)).toList(),
      clues: _clues.map((r) => List<int>.from(r)).toList(),
      size: _size,
    );
    _stateController.add(_state);
  }

  int _calculateScore() {
    var correct = 0;
    var total = 0;
    for (var r = 0; r < _size; r++) {
      for (var c = 0; c < _size; c++) {
        if (_clues[r][c] < 0) continue;
        total++;
        var count = 0;
        if (_horizontalEdges[r][c]) count++;
        if (_horizontalEdges[r + 1][c]) count++;
        if (_verticalEdges[r][c]) count++;
        if (_verticalEdges[r][c + 1]) count++;
        if (count == _clues[r][c]) correct++;
      }
    }
    if (total == 0) return 0;
    return ((correct / total) * 1000).round();
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'slitherlink',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'size': _size,
        'clues': _clues.map((r) => r.toList()).toList(),
        'horizontalEdges': _horizontalEdges.map((r) => r.toList()).toList(),
        'verticalEdges': _verticalEdges.map((r) => r.toList()).toList(),
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _clues = (json['clues'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _horizontalEdges = (json['horizontalEdges'] as List)
        .map((r) => (r as List).cast<bool>())
        .toList();
    _verticalEdges = (json['verticalEdges'] as List)
        .map((r) => (r as List).cast<bool>())
        .toList();
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
