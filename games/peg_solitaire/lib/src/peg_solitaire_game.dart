import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'peg_solitaire_state.dart';

enum BoardShape { english, european, triangle }

class _BoardDef {
  final int size;
  final List<List<bool>> pegs;
  final (int, int) emptyPos;

  const _BoardDef({
    required this.size,
    required this.pegs,
    required this.emptyPos,
  });
}

_BoardDef _buildEnglish() {
  const size = 7;
  final pegs = List.generate(size, (_) => List.filled(size, false));
  final validRows = {
    0: [2, 3, 4],
    1: [2, 3, 4],
    2: [0, 1, 2, 3, 4, 5, 6],
    3: [0, 1, 2, 3, 4, 5, 6],
    4: [0, 1, 2, 3, 4, 5, 6],
    5: [2, 3, 4],
    6: [2, 3, 4],
  };
  for (final entry in validRows.entries) {
    for (final col in entry.value) {
      pegs[entry.key][col] = true;
    }
  }
  pegs[3][3] = false;
  return _BoardDef(size: size, pegs: pegs, emptyPos: (3, 3));
}

_BoardDef _buildEuropean() {
  const size = 7;
  final pegs = List.generate(size, (_) => List.filled(size, false));
  final validRows = {
    0: [2, 3, 4],
    1: [1, 2, 3, 4, 5],
    2: [0, 1, 2, 3, 4, 5, 6],
    3: [0, 1, 2, 3, 4, 5, 6],
    4: [0, 1, 2, 3, 4, 5, 6],
    5: [1, 2, 3, 4, 5],
    6: [2, 3, 4],
  };
  for (final entry in validRows.entries) {
    for (final col in entry.value) {
      pegs[entry.key][col] = true;
    }
  }
  pegs[3][3] = false;
  return _BoardDef(size: size, pegs: pegs, emptyPos: (3, 3));
}

_BoardDef _buildTriangle() {
  const size = 5;
  final pegs = List.generate(size, (_) => List.filled(size, false));
  for (var r = 1; r < size; r++) {
    for (var c = 0; c <= r; c++) {
      pegs[r][c] = true;
    }
  }
  return _BoardDef(size: size, pegs: pegs, emptyPos: (0, 0));
}

class PegSolitaireGame extends GameInstance {
  final BoardShape _boardShape;
  late int _boardSize;
  late List<List<bool>> _board;
  late List<bool> _validCells;
  int? _selectedRow;
  int? _selectedCol;
  int _moveCount = 0;
  final List<PegMove> _movesHistory = [];
  late (int, int) _centerPos;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  PegSolitaireGame({BoardShape boardShape = BoardShape.english})
    : _boardShape = boardShape;

  @override
  late PegSolitaireState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initBoard() {
    _BoardDef def;
    switch (_boardShape) {
      case BoardShape.english:
        def = _buildEnglish();
      case BoardShape.european:
        def = _buildEuropean();
      case BoardShape.triangle:
        def = _buildTriangle();
    }
    _boardSize = def.size;
    _centerPos = _boardShape == BoardShape.triangle ? (2, 1) : def.emptyPos;
    _board = def.pegs.map((row) => List<bool>.from(row)).toList();
    _validCells = List.filled(_boardSize * _boardSize, false);
    for (var r = 0; r < _boardSize; r++) {
      for (var c = 0; c < _boardSize; c++) {
        if (_board[r][c] || (r, c) == def.emptyPos) {
          _validCells[r * _boardSize + c] = true;
        }
      }
    }
    _selectedRow = null;
    _selectedCol = null;
    _moveCount = 0;
    _movesHistory.clear();
  }

  bool _isValidCell(int row, int col) {
    if (row < 0 || row >= _boardSize || col < 0 || col >= _boardSize) {
      return false;
    }
    return _validCells[row * _boardSize + col];
  }

  List<List<bool>> _validCellsToMask() {
    return List.generate(
      _boardSize,
      (r) => List.generate(_boardSize, (c) => _validCells[r * _boardSize + c]),
    );
  }

  bool _hasPeg(int row, int col) {
    if (!_isValidCell(row, col)) return false;
    return _board[row][col];
  }

  int _countPegs() {
    var count = 0;
    for (var r = 0; r < _boardSize; r++) {
      for (var c = 0; c < _boardSize; c++) {
        if (_hasPeg(r, c)) count++;
      }
    }
    return count;
  }

  bool _isMoveValid(int fromRow, int fromCol, int toRow, int toCol) {
    if (!_hasPeg(fromRow, fromCol)) return false;
    if (!_isValidCell(toRow, toCol)) return false;
    if (_hasPeg(toRow, toCol)) return false;

    final dr = toRow - fromRow;
    final dc = toCol - fromCol;

    if ((dr.abs() == 2 && dc == 0) || (dc.abs() == 2 && dr == 0)) {
      final overRow = fromRow + dr ~/ 2;
      final overCol = fromCol + dc ~/ 2;
      return _hasPeg(overRow, overCol);
    }
    return false;
  }

  bool _hasValidMoves() {
    for (var r = 0; r < _boardSize; r++) {
      for (var c = 0; c < _boardSize; c++) {
        if (!_hasPeg(r, c)) continue;
        for (final (dr, dc) in [(-2, 0), (2, 0), (0, -2), (0, 2)]) {
          if (_isMoveValid(r, c, r + dr, c + dc)) return true;
        }
      }
    }
    return false;
  }

  void _executeMove(int fromRow, int fromCol, int toRow, int toCol) {
    final dr = toRow - fromRow;
    final dc = toCol - fromCol;
    final overRow = fromRow + dr ~/ 2;
    final overCol = fromCol + dc ~/ 2;
    _board[fromRow][fromCol] = false;
    _board[overRow][overCol] = false;
    _board[toRow][toCol] = true;
    _moveCount++;
    _movesHistory.add(
      PegMove(
        fromRow: fromRow,
        fromCol: fromCol,
        overRow: overRow,
        overCol: overCol,
        toRow: toRow,
        toCol: toCol,
      ),
    );
  }

  void _undoMove() {
    if (_movesHistory.isEmpty) return;
    final move = _movesHistory.removeLast();
    _board[move.toRow][move.toCol] = false;
    _board[move.overRow][move.overCol] = true;
    _board[move.fromRow][move.fromCol] = true;
    _moveCount--;
  }

  @override
  void init() {
    _initBoard();
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _initBoard();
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
    if (state.status != GameStatus.playing) return;
    if (!_isValidCell(row, col)) return;

    if (_selectedRow == null) {
      if (_hasPeg(row, col)) {
        _selectedRow = row;
        _selectedCol = col;
        _updateState(GameStatus.playing);
      }
      return;
    }

    if (_selectedRow == row && _selectedCol == col) {
      _selectedRow = null;
      _selectedCol = null;
      _updateState(GameStatus.playing);
      return;
    }

    if (_hasPeg(row, col)) {
      _selectedRow = row;
      _selectedCol = col;
      _updateState(GameStatus.playing);
      return;
    }

    if (_isMoveValid(_selectedRow!, _selectedCol!, row, col)) {
      _executeMove(_selectedRow!, _selectedCol!, row, col);
      _selectedRow = null;
      _selectedCol = null;

      final pegsLeft = _countPegs();
      if (pegsLeft == 1 && _hasPeg(_centerPos.$1, _centerPos.$2)) {
        _tickElapsed();
        _updateState(GameStatus.won);
        return;
      }
      if (!_hasValidMoves()) {
        _tickElapsed();
        _updateState(GameStatus.lost);
        return;
      }
      _updateState(GameStatus.playing);
    }
  }

  void undo() {
    if (state.status != GameStatus.playing) return;
    if (_movesHistory.isEmpty) return;
    _selectedRow = null;
    _selectedCol = null;
    _undoMove();
    _updateState(GameStatus.playing);
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  int _calculateScore(GameStatus status) {
    if (status == GameStatus.won) {
      return _moveCount * 25;
    }
    final pegsLeft = _countPegs();
    final totalPegs = _validCells.where((v) => v).length - 1;
    return (totalPegs - pegsLeft) * 10;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    final totalPegs = _validCells.where((v) => v).length - 1;
    final pegsLeft = _countPegs();
    final validMask = _validCellsToMask();
    state = PegSolitaireState(
      status: status,
      score: _calculateScore(status),
      elapsedTime: _accumulatedTime,
      board: _board.map((row) => List<bool>.from(row)).toList(),
      selectedRow: _selectedRow,
      selectedCol: _selectedCol,
      moveCount: _moveCount,
      pegsRemaining: pegsLeft,
      totalPegs: totalPegs,
      boardSize: _boardSize,
      validMask: validMask,
      movesHistory: List<PegMove>.from(_movesHistory),
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'peg_solitaire',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'board': _board.map((row) => List<bool>.from(row)).toList(),
        'boardShape': _boardShape.index,
        'moveCount': _moveCount,
        'movesHistory': _movesHistory.map((m) => m.toJson()).toList(),
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(state.status),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    final shapeIdx = json['boardShape'] as int;
    final savedShape = BoardShape.values[shapeIdx];
    final temp = PegSolitaireGame(boardShape: savedShape);
    temp._initBoard();
    _boardSize = temp._boardSize;
    _centerPos = temp._centerPos;
    _validCells = temp._validCells;
    _board = (json['board'] as List)
        .map((row) => List<bool>.from(row as List))
        .toList();
    _moveCount = json['moveCount'] as int;
    _movesHistory
      ..clear()
      ..addAll(
        (json['movesHistory'] as List).map(
          (m) => PegMove.fromJson(m as Map<String, dynamic>),
        ),
      );
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _selectedRow = null;
    _selectedCol = null;
    _updateState(GameStatus.idle);
  }
}
