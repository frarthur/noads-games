import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'fillomino_generator.dart';
import 'fillomino_state.dart';

class FillominoGame extends GameInstance {
  late FillominoState _state;
  final FillominoGenerator _generator = FillominoGenerator();
  late List<List<int>> _solution;
  late List<List<int?>> _puzzle;
  late List<List<int?>> _userGrid;
  late List<List<bool>> _givenCells;
  final int _size;
  final int _numGiven;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  FillominoGame({required int size, required int numGiven})
    : _size = size,
      _numGiven = numGiven;

  @override
  FillominoState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _generate() {
    _solution = _generator.generateSolution(_size);
    _puzzle = _generator.generatePuzzle(_solution, _numGiven);
    _userGrid = _puzzle.map((r) => r.map((v) => v).toList()).toList();
    _givenCells = List.generate(
      _size,
      (y) => List.generate(_size, (x) => _puzzle[y][x] != null),
    );
  }

  @override
  void init() {
    _state = FillominoState(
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
    _state = FillominoState(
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
    if (_givenCells[row][col]) return;

    if (_state.selectedRow == row && _state.selectedCol == col) {
      _state = _state.copyWith(selectedRow: null, selectedCol: null);
      _updateState(GameStatus.playing);
      return;
    }

    _state = _state.copyWith(selectedRow: row, selectedCol: col);
    _tickElapsed();
    _updateState(GameStatus.playing);
  }

  void setNumber(int number) {
    if (_state.status != GameStatus.playing) return;
    final row = _state.selectedRow;
    final col = _state.selectedCol;
    if (row == null || col == null) return;
    if (_givenCells[row][col]) return;

    _userGrid[row][col] = number;
    _tickElapsed();
    _updateState(GameStatus.playing);

    if (_isComplete()) {
      _updateState(GameStatus.won);
    }
  }

  void eraseCell(int row, int col) {
    if (_state.status != GameStatus.playing) return;
    if (_givenCells[row][col]) return;
    _userGrid[row][col] = null;
    _tickElapsed();
    _updateState(GameStatus.playing);
  }

  void clearSelected() {
    final row = _state.selectedRow;
    final col = _state.selectedCol;
    if (row != null && col != null) {
      eraseCell(row, col);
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

  void _updateState(GameStatus status) {
    _state = FillominoState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      puzzle: _puzzle.map((r) => List<int?>.from(r)).toList(),
      solution: _solution,
      userGrid: _userGrid.map((r) => List<int?>.from(r)).toList(),
      givenCells: _givenCells,
      selectedRow: _state.selectedRow,
      selectedCol: _state.selectedCol,
      size: _size,
    );
    _stateController.add(_state);
  }

  int _calculateScore() {
    var correct = 0;
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        if (_userGrid[y][x] != null && !_givenCells[y][x]) {
          if (_userGrid[y][x] == _solution[y][x]) correct++;
        }
      }
    }
    final total = _size * _size - _numGiven;
    if (total == 0) return 0;
    return ((correct / total) * 1000).round();
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'fillomino',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'size': _size,
        'numGiven': _numGiven,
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
