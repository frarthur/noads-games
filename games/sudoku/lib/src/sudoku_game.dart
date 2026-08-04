import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'sudoku_state.dart';
import 'sudoku_generator.dart';

class SudokuGame extends GameInstance {
  late SudokuState _state;
  final SudokuGenerator _generator = SudokuGenerator();
  late List<List<int>> _solution;
  late List<List<int>> _puzzle;
  late List<List<int?>> _userGrid;
  late List<List<bool>> _givenCells;
  late List<List<Set<int>>> _notes;
  bool _pencilMode = false;
  int _errors = 0;
  final int _cluesToRemove;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  SudokuGame({int cluesToRemove = 40}) : _cluesToRemove = cluesToRemove;

  @override
  SudokuState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _generate() {
    _solution = _generator.generateSolution();
    _puzzle = _generator.generatePuzzle(_solution, _cluesToRemove);
    _userGrid = List.generate(9, (_) => List.filled(9, null));
    _notes = List.generate(9, (_) => List.generate(9, (_) => <int>{}));
    _givenCells = List.generate(
      9,
      (y) => List.generate(9, (x) => _puzzle[y][x] != 0),
    );
    for (var y = 0; y < 9; y++) {
      for (var x = 0; x < 9; x++) {
        if (_givenCells[y][x]) {
          _userGrid[y][x] = _puzzle[y][x];
        }
      }
    }
    _errors = 0;
    _pencilMode = false;
  }

  @override
  void init() {
    _state = SudokuState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(9, (_) => List.filled(9, 0)),
      solution: List.generate(9, (_) => List.filled(9, 0)),
      userGrid: List.generate(9, (_) => List.filled(9, null)),
      givenCells: List.generate(9, (_) => List.filled(9, false)),
    );
    _generate();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _state = SudokuState(
      status: GameStatus.idle,
      score: 0,
      elapsedTime: Duration.zero,
      puzzle: List.generate(9, (_) => List.filled(9, 0)),
      solution: List.generate(9, (_) => List.filled(9, 0)),
      userGrid: List.generate(9, (_) => List.filled(9, null)),
      givenCells: List.generate(9, (_) => List.filled(9, false)),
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

  void placeNumber(int row, int col, int number) {
    if (_state.status != GameStatus.playing) return;
    if (_givenCells[row][col]) return;

    _userGrid[row][col] = number;
    _notes[row][col].clear();

    final boxRow = row - row % 3;
    final boxCol = col - col % 3;
    for (var y = 0; y < 9; y++) {
      for (var x = 0; x < 9; x++) {
        if (y == row ||
            x == col ||
            (y >= boxRow && y < boxRow + 3 && x >= boxCol && x < boxCol + 3)) {
          _notes[y][x].remove(number);
        }
      }
    }

    if (_solution[row][col] != number) {
      _errors++;
    }

    _tickElapsed();
    _updateState(GameStatus.playing);

    if (_isComplete()) {
      _updateState(GameStatus.won);
    }
  }

  void eraseCell(int row, int col) {
    if (_state.status != GameStatus.playing) return;
    if (_givenCells[row][col]) return;
    if (_pencilMode) {
      _notes[row][col].clear();
    } else {
      _userGrid[row][col] = null;
    }
    _updateState(GameStatus.playing);
  }

  void togglePencilMode() {
    _pencilMode = !_pencilMode;
    _updateState(_state.status);
  }

  void toggleNote(int row, int col, int number) {
    if (_state.status != GameStatus.playing) return;
    if (_givenCells[row][col]) return;
    if (_userGrid[row][col] != null) return;
    final cellNotes = _notes[row][col];
    if (!cellNotes.add(number)) {
      cellNotes.remove(number);
    }
    _updateState(GameStatus.playing);
  }

  bool _isComplete() {
    for (var y = 0; y < 9; y++) {
      for (var x = 0; x < 9; x++) {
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
    _state = SudokuState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      puzzle: _puzzle,
      solution: _solution,
      userGrid: _userGrid.map((r) => List<int?>.from(r)).toList(),
      givenCells: _givenCells,
      notes: _notes
          .map((r) => r.map((s) => Set<int>.from(s)).toList())
          .toList(),
      pencilMode: _pencilMode,
      selectedRow: selectedRow ?? _state.selectedRow,
      selectedCol: selectedCol ?? _state.selectedCol,
      errors: _errors,
    );
    _stateController.add(_state);
  }

  void selectCell(int row, int col) {
    _updateState(_state.status, selectedRow: row, selectedCol: col);
  }

  int _calculateScore() {
    var filled = 0;
    for (var y = 0; y < 9; y++) {
      for (var x = 0; x < 9; x++) {
        if (_userGrid[y][x] != null) filled++;
      }
    }
    final max = 1000;
    final penalty = _errors * 50;
    final base = (filled / 81) * max;
    final score = (base - penalty).round();
    return score.clamp(0, max);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'sudoku',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'puzzle': _puzzle,
        'solution': _solution,
        'userGrid': _userGrid.map((r) => r.map((c) => c).toList()).toList(),
        'givenCells': _givenCells.map((r) => r.map((c) => c).toList()).toList(),
        'notes': _notes.map((r) => r.map((s) => s.toList()).toList()).toList(),
        'pencilMode': _pencilMode,
        'errors': _errors,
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
    _solution = (json['solution'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    _userGrid = (json['userGrid'] as List)
        .map((r) => (r as List).map((c) => c as int?).toList())
        .toList();
    _givenCells = (json['givenCells'] as List)
        .map((r) => (r as List).cast<bool>())
        .toList();
    final savedNotes = json['notes'] as List?;
    if (savedNotes != null) {
      _notes = savedNotes
          .map(
            (r) => (r as List)
                .map((s) => (s as List).cast<int>().toSet())
                .toList(),
          )
          .toList();
    } else {
      _notes = List.generate(9, (_) => List.generate(9, (_) => <int>{}));
    }
    _pencilMode = json['pencilMode'] as bool? ?? false;
    _errors = json['errors'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
