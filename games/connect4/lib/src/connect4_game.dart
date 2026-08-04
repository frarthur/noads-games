import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import 'connect4_state.dart';

class Connect4Game extends GameInstance {
  static const _rows = 6;
  static const _cols = 7;

  List<List<int>> _board = [];
  int _currentPlayer = 1;
  int _lastCol = -1;
  int _lastRow = -1;
  bool _botThinking = false;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  late Connect4State state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  void _initBoard() {
    _board = List.generate(_rows, (_) => List.filled(_cols, 0));
    _currentPlayer = 1;
    _lastCol = -1;
    _lastRow = -1;
    _botThinking = false;
  }

  int _getLowestEmptyRow(int col) {
    for (var r = _rows - 1; r >= 0; r--) {
      if (_board[r][col] == 0) return r;
    }
    return -1;
  }

  bool _checkWin(int row, int col, int player) {
    final directions = [
      [0, 1],
      [1, 0],
      [1, 1],
      [1, -1],
    ];
    for (final dir in directions) {
      var count = 1;
      var r = row + dir[0];
      var c = col + dir[1];
      while (r >= 0 &&
          r < _rows &&
          c >= 0 &&
          c < _cols &&
          _board[r][c] == player) {
        count++;
        r += dir[0];
        c += dir[1];
      }
      r = row - dir[0];
      c = col - dir[1];
      while (r >= 0 &&
          r < _rows &&
          c >= 0 &&
          c < _cols &&
          _board[r][c] == player) {
        count++;
        r -= dir[0];
        c -= dir[1];
      }
      if (count >= 4) return true;
    }
    return false;
  }

  bool _isBoardFull() {
    for (var c = 0; c < _cols; c++) {
      if (_board[0][c] == 0) return false;
    }
    return true;
  }

  int _evaluateWindow(List<int> window, int player) {
    final opp = player == 1 ? 2 : 1;
    var score = 0;
    final pCount = window.where((w) => w == player).length;
    final oCount = window.where((w) => w == opp).length;
    if (oCount == 0) {
      if (pCount == 4) score += 100;
      if (pCount == 3) score += 5;
      if (pCount == 2) score += 2;
    }
    if (pCount == 0) {
      if (oCount == 3) score -= 4;
    }
    return score;
  }

  int _scoreBoard() {
    var score = 0;
    final centerCol = _cols ~/ 2;
    for (var r = 0; r < _rows; r++) {
      if (_board[r][centerCol] == 2) score += 3;
    }
    for (var r = 0; r < _rows; r++) {
      for (var c = 0; c < _cols - 3; c++) {
        final window = [
          _board[r][c],
          _board[r][c + 1],
          _board[r][c + 2],
          _board[r][c + 3],
        ];
        score += _evaluateWindow(window, 2);
      }
    }
    for (var c = 0; c < _cols; c++) {
      for (var r = 0; r < _rows - 3; r++) {
        final window = [
          _board[r][c],
          _board[r + 1][c],
          _board[r + 2][c],
          _board[r + 3][c],
        ];
        score += _evaluateWindow(window, 2);
      }
    }
    for (var r = 0; r < _rows - 3; r++) {
      for (var c = 0; c < _cols - 3; c++) {
        final window = [
          _board[r][c],
          _board[r + 1][c + 1],
          _board[r + 2][c + 2],
          _board[r + 3][c + 3],
        ];
        score += _evaluateWindow(window, 2);
      }
    }
    for (var r = 3; r < _rows; r++) {
      for (var c = 0; c < _cols - 3; c++) {
        final window = [
          _board[r][c],
          _board[r - 1][c + 1],
          _board[r - 2][c + 2],
          _board[r - 3][c + 3],
        ];
        score += _evaluateWindow(window, 2);
      }
    }
    return score;
  }

  List<int> _getValidCols() {
    final cols = <int>[];
    for (var c = 0; c < _cols; c++) {
      if (_board[0][c] == 0) cols.add(c);
    }
    return cols;
  }

  bool _isTerminal() {
    for (var r = 0; r < _rows; r++) {
      for (var c = 0; c < _cols; c++) {
        if (_board[r][c] != 0) {
          if (_checkWin(r, c, 1) || _checkWin(r, c, 2)) return true;
        }
      }
    }
    return _isBoardFull();
  }

  int _minimax(int depth, int alpha, int beta, bool maximizing) {
    final validCols = _getValidCols();
    final isTerm = _isTerminal();
    if (depth == 0 || isTerm) {
      if (isTerm) {
        for (var r = 0; r < _rows; r++) {
          for (var c = 0; c < _cols; c++) {
            if (_board[r][c] == 2 && _checkWin(r, c, 2)) return 1000;
            if (_board[r][c] == 1 && _checkWin(r, c, 1)) return -1000;
          }
        }
        return 0;
      }
      return _scoreBoard();
    }

    if (maximizing) {
      var value = -100000;
      for (final col in validCols) {
        final row = _getLowestEmptyRow(col);
        _board[row][col] = 2;
        value = max(value, _minimax(depth - 1, alpha, beta, false));
        _board[row][col] = 0;
        alpha = max(alpha, value);
        if (alpha >= beta) break;
      }
      return value;
    } else {
      var value = 100000;
      for (final col in validCols) {
        final row = _getLowestEmptyRow(col);
        _board[row][col] = 1;
        value = min(value, _minimax(depth - 1, alpha, beta, true));
        _board[row][col] = 0;
        beta = min(beta, value);
        if (beta <= alpha) break;
      }
      return value;
    }
  }

  int _botMove() {
    final validCols = _getValidCols()..shuffle(Random());
    var bestScore = -100000;
    var bestCol = validCols.first;
    for (final col in validCols) {
      final row = _getLowestEmptyRow(col);
      _board[row][col] = 2;
      final score = _minimax(5, -100000, 100000, false);
      _board[row][col] = 0;
      if (score > bestScore) {
        bestScore = score;
        bestCol = col;
      }
    }
    return bestCol;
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

  Future<void> dropPiece(int col) async {
    if (state.status != GameStatus.playing) return;
    if (_currentPlayer != 1) return;
    if (_botThinking) return;

    final row = _getLowestEmptyRow(col);
    if (row == -1) return;

    _board[row][col] = 1;
    _lastCol = col;
    _lastRow = row;
    _updateState(GameStatus.playing);

    if (_checkWin(row, col, 1)) {
      _tickElapsed();
      _updateState(GameStatus.won);
      return;
    }
    if (_isBoardFull()) {
      _tickElapsed();
      _updateState(GameStatus.won);
      return;
    }

    _currentPlayer = 2;
    _botThinking = true;
    _updateState(GameStatus.playing);

    await Future.delayed(const Duration(milliseconds: 500));
    if (state.status != GameStatus.playing) return;

    final botCol = _botMove();
    final botRow = _getLowestEmptyRow(botCol);
    _board[botRow][botCol] = 2;
    _lastCol = botCol;
    _lastRow = botRow;
    _botThinking = false;

    if (_checkWin(botRow, botCol, 2)) {
      _tickElapsed();
      _updateState(GameStatus.lost);
      return;
    }
    if (_isBoardFull()) {
      _tickElapsed();
      _updateState(GameStatus.won);
      return;
    }

    _currentPlayer = 1;
    _updateState(GameStatus.playing);
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  int _calculateScore() {
    for (var r = 0; r < _rows; r++) {
      for (var c = 0; c < _cols; c++) {
        if (_board[r][c] == 1 && _checkWin(r, c, 1)) return 100;
      }
    }
    return 0;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    final boardCopy = _board.map((row) => List<int>.from(row)).toList();
    state = Connect4State(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      board: boardCopy,
      currentPlayer: _currentPlayer,
      lastCol: _lastCol,
      lastRow: _lastRow,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'connect4',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'board': _board.map((row) => List<int>.from(row)).toList(),
        'currentPlayer': _currentPlayer,
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _board = (json['board'] as List)
        .map((row) => List<int>.from(row as List))
        .toList();
    _currentPlayer = json['currentPlayer'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
