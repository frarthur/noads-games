import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'binary_generator.dart';
import 'binary_state.dart';

class BinaryGame extends GameInstance {
  late BinaryState _state;
  final BinaryGenerator _generator = BinaryGenerator();
  late List<List<int>> _solution;
  late List<List<int?>> _puzzle;
  late List<List<int?>> _userGrid;
  late List<List<bool>> _givenCells;
  final int _size;
  final int _minClues;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  BinaryGame({required int size, required int minClues})
    : _size = size,
      _minClues = minClues;

  @override
  BinaryState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _generate() {
    _solution = _generator.generateSolution(_size);
    _puzzle = _generator.generatePuzzle(_solution, minClues: _minClues);
    _userGrid = List.generate(_size, (_) => List.filled(_size, null));
    _givenCells = List.generate(
      _size,
      (y) => List.generate(_size, (x) => _puzzle[y][x] != null),
    );
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        if (_givenCells[y][x]) {
          _userGrid[y][x] = _puzzle[y][x];
        }
      }
    }
  }

  @override
  void init() {
    _state = BinaryState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(_size, (_) => List.filled(_size, null)),
      solution: List.generate(_size, (_) => List.filled(_size, 0)),
      userGrid: List.generate(_size, (_) => List.filled(_size, null)),
      givenCells: List.generate(_size, (_) => List.filled(_size, false)),
      size: _size,
    );
    _generate();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _state = BinaryState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(_size, (_) => List.filled(_size, null)),
      solution: List.generate(_size, (_) => List.filled(_size, 0)),
      userGrid: List.generate(_size, (_) => List.filled(_size, null)),
      givenCells: List.generate(_size, (_) => List.filled(_size, false)),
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

  void cellTap(int row, int col) {
    if (_state.status != GameStatus.playing) return;

    if (!_givenCells[row][col]) {
      final current = _userGrid[row][col];
      if (current == null) {
        _userGrid[row][col] = 0;
      } else if (current == 0) {
        _userGrid[row][col] = 1;
      } else {
        _userGrid[row][col] = null;
      }
    }

    _tickElapsed();
    _updateState(GameStatus.playing, selectedRow: row, selectedCol: col);

    if (_isComplete()) {
      _updateState(GameStatus.won);
    }
  }

  bool _isComplete() {
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        if (_userGrid[y][x] != _solution[y][x]) return false;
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

  void _updateState(GameStatus status, {int? selectedRow, int? selectedCol}) {
    _state = BinaryState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      puzzle: _puzzle.map((r) => List<int?>.from(r)).toList(),
      solution: _solution,
      userGrid: _userGrid.map((r) => List<int?>.from(r)).toList(),
      givenCells: _givenCells,
      selectedRow: selectedRow ?? _state.selectedRow,
      selectedCol: selectedCol ?? _state.selectedCol,
      size: _size,
    );
    _stateController.add(_state);
  }

  int _calculateScore() {
    var filled = 0;
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        if (_userGrid[y][x] != null) filled++;
      }
    }
    final total = _size * _size;
    return ((filled / total) * 1000).round();
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'binary_puzzle',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'size': _size,
        'puzzle': _puzzle.map((r) => r.map((c) => c).toList()).toList(),
        'solution': _solution,
        'userGrid': _userGrid.map((r) => r.map((c) => c).toList()).toList(),
        'givenCells': _givenCells.map((r) => r.map((c) => c).toList()).toList(),
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _solution = (json['solution'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _puzzle = (json['puzzle'] as List)
        .map((r) => (r as List).map((c) => c as int?).toList())
        .toList();
    _userGrid = (json['userGrid'] as List)
        .map((r) => (r as List).map((c) => c as int?).toList())
        .toList();
    _givenCells = (json['givenCells'] as List)
        .map((r) => (r as List).cast<bool>())
        .toList();
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
