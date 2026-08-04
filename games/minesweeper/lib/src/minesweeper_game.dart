import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'minesweeper_generator.dart';
import 'minesweeper_state.dart';

class MinesweeperGame extends GameInstance {
  late MinesweeperState _state;
  final MinesweeperGenerator _generator = MinesweeperGenerator();
  late List<List<bool>> _mines;
  late List<List<CellState>> _cells;
  late List<List<int>> _adjacentCounts;
  int _rows;
  int _cols;
  int _mineCount;
  bool _firstClick = true;
  int _flagsPlaced = 0;
  int _revealedCount = 0;
  bool _flagMode = false;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  MinesweeperGame({
    required int rows,
    required int cols,
    required int mineCount,
  }) : _rows = rows,
       _cols = cols,
       _mineCount = mineCount;

  @override
  MinesweeperState get state => _state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initGrid() {
    _mines = List.generate(_rows, (_) => List.filled(_cols, false));
    _adjacentCounts = List.generate(_rows, (_) => List.filled(_cols, 0));
    _cells = List.generate(_rows, (_) => List.filled(_cols, CellState.hidden));
    _firstClick = true;
    _flagsPlaced = 0;
    _revealedCount = 0;
    _flagMode = false;
  }

  void _placeMines(int safeRow, int safeCol) {
    _mines = _generator.generateMines(
      rows: _rows,
      cols: _cols,
      mineCount: _mineCount,
      safeRow: safeRow,
      safeCol: safeCol,
    );
    _adjacentCounts = _generator.computeAdjacentCounts(
      _mines,
      rows: _rows,
      cols: _cols,
    );
  }

  @override
  void init() {
    _state = _createInitialState(GameStatus.idle);
    _initGrid();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _state = _createInitialState(GameStatus.idle);
    _initGrid();
    _accumulatedTime = Duration.zero;
    _startTime = DateTime.now();
    _updateState(GameStatus.playing);
  }

  MinesweeperState _createInitialState(GameStatus status) {
    return MinesweeperState(
      status: status,
      score: 0,
      elapsedTime: Duration.zero,
      cells: List.generate(_rows, (_) => List.filled(_cols, CellState.hidden)),
      adjacentCounts: List.generate(_rows, (_) => List.filled(_cols, 0)),
      remainingMines: _mineCount,
      rows: _rows,
      cols: _cols,
    );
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
    if (_flagMode) {
      _toggleFlag(row, col);
    } else {
      _revealCell(row, col);
    }
  }

  void toggleFlagMode() {
    _flagMode = !_flagMode;
    _updateState(GameStatus.playing);
  }

  void _revealCell(int row, int col) {
    if (row < 0 || row >= _rows || col < 0 || col >= _cols) return;
    if (_cells[row][col] == CellState.revealed) return;
    if (_cells[row][col] == CellState.flagged) return;

    if (_firstClick) {
      _placeMines(row, col);
      _firstClick = false;
    }

    if (_mines[row][col]) {
      _cells[row][col] = CellState.revealed;
      _revealAllMines();
      _updateState(GameStatus.lost);
      return;
    }

    _floodFillReveal(row, col);
    _tickElapsed();
    _updateState(GameStatus.playing);
    _checkWin();
  }

  void _toggleFlag(int row, int col) {
    if (_cells[row][col] == CellState.revealed) return;

    if (_cells[row][col] == CellState.flagged) {
      _cells[row][col] = CellState.hidden;
      _flagsPlaced--;
    } else {
      _cells[row][col] = CellState.flagged;
      _flagsPlaced++;
    }

    _tickElapsed();
    _updateState(GameStatus.playing);
    _checkWin();
  }

  void _checkWin() {
    final total = _rows * _cols;
    if (_revealedCount >= total - _mineCount) {
      _updateState(GameStatus.won);
      return;
    }
    var flaggedMines = 0;
    for (var r = 0; r < _rows; r++) {
      for (var c = 0; c < _cols; c++) {
        if (_cells[r][c] == CellState.flagged && _mines[r][c]) {
          flaggedMines++;
        }
      }
    }
    if (_flagsPlaced == _mineCount && flaggedMines == _mineCount) {
      _updateState(GameStatus.won);
    }
  }

  void _floodFillReveal(int row, int col) {
    if (row < 0 || row >= _rows || col < 0 || col >= _cols) return;
    if (_cells[row][col] == CellState.revealed) return;
    if (_cells[row][col] == CellState.flagged) return;
    if (_mines[row][col]) return;

    _cells[row][col] = CellState.revealed;
    _revealedCount++;

    if (_adjacentCounts[row][col] == 0) {
      for (var dr = -1; dr <= 1; dr++) {
        for (var dc = -1; dc <= 1; dc++) {
          if (dr == 0 && dc == 0) continue;
          _floodFillReveal(row + dr, col + dc);
        }
      }
    }
  }

  void _revealAllMines() {
    for (var r = 0; r < _rows; r++) {
      for (var c = 0; c < _cols; c++) {
        if (_mines[r][c] && _cells[r][c] != CellState.flagged) {
          _cells[r][c] = CellState.revealed;
        }
      }
    }
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  void _updateState(GameStatus status) {
    _state = MinesweeperState(
      status: status,
      score: _revealedCount,
      elapsedTime: _accumulatedTime,
      cells: _cells.map((r) => List<CellState>.from(r)).toList(),
      adjacentCounts: _adjacentCounts.map((r) => List<int>.from(r)).toList(),
      remainingMines: _mineCount - _flagsPlaced,
      flagMode: _flagMode,
      rows: _rows,
      cols: _cols,
    );
    _stateController.add(_state);
  }

  @override
  Future<SaveData> save() async {
    final cellStates = _cells
        .map((r) => r.map((c) => c.index).toList())
        .toList();
    return SaveData(
      gameId: 'minesweeper',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'rows': _rows,
        'cols': _cols,
        'mineCount': _mineCount,
        'mines': _mines.map((r) => r.map((c) => c).toList()).toList(),
        'adjacentCounts': _adjacentCounts
            .map((r) => r.map((c) => c).toList())
            .toList(),
        'cells': cellStates,
        'firstClick': _firstClick,
        'flagsPlaced': _flagsPlaced,
        'revealedCount': _revealedCount,
        'flagMode': _flagMode,
        'elapsedMs': _accumulatedTime.inMilliseconds,
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _rows = json['rows'] as int;
    _cols = json['cols'] as int;
    _mineCount = json['mineCount'] as int;
    _mines = (json['mines'] as List)
        .map((r) => (r as List).cast<bool>())
        .toList();
    _adjacentCounts = (json['adjacentCounts'] as List)
        .map((r) => (r as List).cast<int>())
        .toList();
    final cellIndices = json['cells'] as List;
    _cells = cellIndices
        .map((r) => (r as List).map((c) => CellState.values[c as int]).toList())
        .toList()
        .cast<List<CellState>>();
    _firstClick = json['firstClick'] as bool;
    _flagsPlaced = json['flagsPlaced'] as int;
    _revealedCount = json['revealedCount'] as int;
    _flagMode = json['flagMode'] as bool? ?? false;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
