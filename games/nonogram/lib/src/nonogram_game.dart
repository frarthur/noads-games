import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'nonogram_generator.dart';
import 'nonogram_state.dart';

class NonogramGame extends GameInstance {
  late NonogramState _state;
  final NonogramGenerator _generator = NonogramGenerator();
  late List<List<int>> _solution;
  late List<List<int>> _userGrid;
  late List<List<int>> _rowClues;
  late List<List<int>> _colClues;
  late List<List<bool>> _givenCells;
  final int _size;
  final double _fillRatio;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  NonogramGame({required int size, required double fillRatio})
    : _size = size,
      _fillRatio = fillRatio;

  @override
  NonogramState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _generate() {
    _solution = _generator.generateSolution(_size, _fillRatio);
    _rowClues = _generator.buildRowClues(_solution);
    _colClues = _generator.buildColClues(_solution);
    _userGrid = List.generate(_size, (_) => List.filled(_size, 0));
    _givenCells = List.generate(_size, (_) => List.filled(_size, false));
  }

  List<List<int>> _emptyGrid() =>
      List.generate(_size, (_) => List.filled(_size, 0));

  @override
  void init() {
    _state = NonogramState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      solution: _emptyGrid(),
      userGrid: _emptyGrid(),
      rowClues: List.generate(_size, (_) => <int>[]),
      colClues: List.generate(_size, (_) => <int>[]),
      givenCells: List.generate(_size, (_) => List.filled(_size, false)),
      size: _size,
    );
    _generate();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _state = NonogramState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      solution: _emptyGrid(),
      userGrid: _emptyGrid(),
      rowClues: List.generate(_size, (_) => <int>[]),
      colClues: List.generate(_size, (_) => <int>[]),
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
    final current = _userGrid[row][col];
    if (current == 0) {
      _userGrid[row][col] = 1;
    } else if (current == 1) {
      _userGrid[row][col] = -1;
    } else {
      _userGrid[row][col] = 0;
    }
    _tickElapsed();
    _updateState(GameStatus.playing);
    if (_isComplete()) {
      _updateState(GameStatus.won);
    }
  }

  void cellCross(int row, int col) {
    if (_state.status != GameStatus.playing) return;
    if (_userGrid[row][col] != -1) {
      _userGrid[row][col] = -1;
    } else {
      _userGrid[row][col] = 0;
    }
    _tickElapsed();
    _updateState(GameStatus.playing);
  }

  bool _isComplete() {
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        final expected = _solution[y][x];
        final current = _userGrid[y][x];
        if (expected == 1 && current != 1) return false;
        if (expected == 0 && current == 1) return false;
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
    _state = NonogramState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      solution: _solution,
      userGrid: _userGrid.map((r) => List<int>.from(r)).toList(),
      rowClues: _rowClues,
      colClues: _colClues,
      givenCells: _givenCells,
      size: _size,
    );
    _stateController.add(_state);
  }

  int _calculateScore() {
    var correct = 0;
    var totalFilled = 0;
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        if (_userGrid[y][x] == 1) {
          totalFilled++;
          if (_solution[y][x] == 1) correct++;
        }
      }
    }
    final totalSolution = _solution.fold<int>(
      0,
      (sum, row) => sum + row.where((c) => c == 1).length,
    );
    if (totalSolution == 0) return 0;
    final progress = correct / totalSolution;
    final penalty = (totalFilled - correct).clamp(0, totalSolution) * 0.5;
    final raw = (progress * 1000 - penalty * 50).round();
    return raw.clamp(0, 1000);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'nonogram',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'size': _size,
        'fillRatio': _fillRatio,
        'solution': _solution,
        'rowClues': _rowClues,
        'colClues': _colClues,
        'userGrid': _userGrid.map((r) => r.map((c) => c).toList()).toList(),
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    final savedSize = json['size'] as int;
    if (savedSize != _size) {
      throw StateError('Loaded game size $savedSize does not match $_size');
    }
    _solution = (json['solution'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _rowClues = (json['rowClues'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _colClues = (json['colClues'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _userGrid = (json['userGrid'] as List)
        .map((r) => (r as List).map((c) => c as int).toList())
        .toList();
    _givenCells = List.generate(_size, (_) => List.filled(_size, false));
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
