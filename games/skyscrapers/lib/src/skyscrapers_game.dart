import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'skyscrapers_state.dart';
import 'skyscrapers_generator.dart';

class SkyscrapersGame extends GameInstance {
  late SkyscrapersState _state;
  final SkyscrapersGenerator _generator = SkyscrapersGenerator();
  late List<List<int>> _solution;
  late List<List<int?>> _puzzle;
  late List<List<int?>> _userGrid;
  late List<List<bool>> _givenCells;
  late List<int> _topClues;
  late List<int> _bottomClues;
  late List<int> _leftClues;
  late List<int> _rightClues;
  final int _size;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  SkyscrapersGame({required int size}) : _size = size;

  @override
  SkyscrapersState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _generate() {
    _solution = _generator.generateSolution(_size);
    _topClues = _generator.computeTopClues(_solution, _size);
    _bottomClues = _generator.computeBottomClues(_solution, _size);
    _leftClues = _generator.computeLeftClues(_solution, _size);
    _rightClues = _generator.computeRightClues(_solution, _size);

    final cluesToKeep = (_size * _size / 3).ceil();
    final result = _generator.generatePuzzle(
      _solution,
      _topClues,
      _bottomClues,
      _leftClues,
      _rightClues,
      _size,
      cluesToKeep,
    );
    _puzzle = result.$1;
    _givenCells = result.$2;

    _userGrid = List.generate(_size, (_) => List.filled(_size, null));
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
    _state = _emptyState(GameStatus.idle);
    _generate();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _state = _emptyState(GameStatus.idle);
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

  void selectCell(int row, int col) {
    _updateState(_state.status, selectedRow: row, selectedCol: col);
  }

  void placeNumber(int row, int col, int number) {
    if (_state.status != GameStatus.playing) return;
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
    _updateState(GameStatus.playing);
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
    _state = SkyscrapersState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      solution: _solution,
      puzzle: _puzzle,
      givenCells: _givenCells,
      topClues: _topClues,
      bottomClues: _bottomClues,
      leftClues: _leftClues,
      rightClues: _rightClues,
      userGrid: _userGrid.map((r) => List<int?>.from(r)).toList(),
      selectedRow: selectedRow ?? _state.selectedRow,
      selectedCol: selectedCol ?? _state.selectedCol,
      size: _size,
    );
    _stateController.add(_state);
  }

  SkyscrapersState _emptyState(GameStatus status) {
    return SkyscrapersState(
      status: status,
      score: 0,
      elapsedTime: Duration.zero,
      solution: List.generate(_size, (_) => List.filled(_size, 0)),
      puzzle: List.generate(_size, (_) => List.filled(_size, null)),
      givenCells: List.generate(_size, (_) => List.filled(_size, false)),
      topClues: List.filled(_size, 0),
      bottomClues: List.filled(_size, 0),
      leftClues: List.filled(_size, 0),
      rightClues: List.filled(_size, 0),
      userGrid: List.generate(_size, (_) => List.filled(_size, null)),
      size: _size,
    );
  }

  int _calculateScore() {
    var filled = 0;
    for (var y = 0; y < _size; y++) {
      for (var x = 0; x < _size; x++) {
        if (_userGrid[y][x] != null) filled++;
      }
    }
    final max = 1000;
    return ((filled / (_size * _size)) * max).round().clamp(0, max);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'skyscrapers',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'size': _size,
        'solution': _solution,
        'puzzle': _puzzle.map((r) => r.map((c) => c).toList()).toList(),
        'userGrid': _userGrid.map((r) => r.map((c) => c).toList()).toList(),
        'givenCells': _givenCells.map((r) => r.map((c) => c).toList()).toList(),
        'topClues': _topClues,
        'bottomClues': _bottomClues,
        'leftClues': _leftClues,
        'rightClues': _rightClues,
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
    _topClues = (json['topClues'] as List).cast<int>();
    _bottomClues = (json['bottomClues'] as List).cast<int>();
    _leftClues = (json['leftClues'] as List).cast<int>();
    _rightClues = (json['rightClues'] as List).cast<int>();
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
