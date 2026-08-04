import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'futoshiki_state.dart';
import 'futoshiki_generator.dart';

class FutoshikiGame extends GameInstance {
  late FutoshikiState _state;
  final FutoshikiGenerator _generator = FutoshikiGenerator();
  final int _size;
  late List<List<int>> _solution;
  late List<List<int?>> _puzzle;
  late List<List<bool>> _givenCells;
  late List<List<String?>> _horizontalInequalities;
  late List<List<String?>> _verticalInequalities;
  late List<List<int?>> _userGrid;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  FutoshikiGame({required int size}) : _size = size;

  @override
  FutoshikiState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _generate() {
    _solution = _generator.generateSolution(_size);
    _horizontalInequalities = _generator.generateHorizontalInequalities(
      _solution,
      _size,
    );
    _verticalInequalities = _generator.generateVerticalInequalities(
      _solution,
      _size,
    );
    final totalCells = _size * _size;
    final cluesToKeep = totalCells ~/ 2;
    final cluesToRemove = totalCells - cluesToKeep;
    _puzzle = _generator.generatePuzzle(_solution, _size, cluesToRemove);
    _givenCells = List.generate(
      _size,
      (y) => List.generate(_size, (x) => _puzzle[y][x] != null),
    );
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
    _state = FutoshikiState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      solution: List.generate(_size, (_) => List.filled(_size, 0)),
      puzzle: List.generate(_size, (_) => List.filled(_size, null)),
      givenCells: List.generate(_size, (_) => List.filled(_size, false)),
      horizontalInequalities: List.generate(
        _size,
        (_) => List.filled(_size - 1, null),
      ),
      verticalInequalities: List.generate(
        _size - 1,
        (_) => List.filled(_size, null),
      ),
      userGrid: List.generate(_size, (_) => List.filled(_size, null)),
      size: _size,
    );
    _generate();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _state = FutoshikiState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      solution: List.generate(_size, (_) => List.filled(_size, 0)),
      puzzle: List.generate(_size, (_) => List.filled(_size, null)),
      givenCells: List.generate(_size, (_) => List.filled(_size, false)),
      horizontalInequalities: List.generate(
        _size,
        (_) => List.filled(_size - 1, null),
      ),
      verticalInequalities: List.generate(
        _size - 1,
        (_) => List.filled(_size, null),
      ),
      userGrid: List.generate(_size, (_) => List.filled(_size, null)),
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
    _state = FutoshikiState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      solution: _solution,
      puzzle: _puzzle.map((r) => List<int?>.from(r)).toList(),
      givenCells: _givenCells,
      horizontalInequalities: _horizontalInequalities
          .map((r) => List<String?>.from(r))
          .toList(),
      verticalInequalities: _verticalInequalities
          .map((r) => List<String?>.from(r))
          .toList(),
      userGrid: _userGrid.map((r) => List<int?>.from(r)).toList(),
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
    final max = 1000;
    return (filled / total * max).round();
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'futoshiki',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'size': _size,
        'solution': _solution,
        'puzzle': _puzzle.map((r) => r.map((c) => c).toList()).toList(),
        'givenCells': _givenCells.map((r) => r.map((c) => c).toList()).toList(),
        'horizontalInequalities': _horizontalInequalities
            .map((r) => r.map((c) => c).toList())
            .toList(),
        'verticalInequalities': _verticalInequalities
            .map((r) => r.map((c) => c).toList())
            .toList(),
        'userGrid': _userGrid.map((r) => r.map((c) => c).toList()).toList(),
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
    _givenCells = (json['givenCells'] as List)
        .map((r) => (r as List).cast<bool>())
        .toList();
    _horizontalInequalities = (json['horizontalInequalities'] as List)
        .map((r) => (r as List).map((c) => c as String?).toList())
        .toList();
    _verticalInequalities = (json['verticalInequalities'] as List)
        .map((r) => (r as List).map((c) => c as String?).toList())
        .toList();
    _userGrid = (json['userGrid'] as List)
        .map((r) => (r as List).map((c) => c as int?).toList())
        .toList();
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
