import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'tictactoe_state.dart';

class TicTacToeGame extends GameInstance {
  List<int> _board = List.filled(9, 0);
  int _currentPlayer = 1;
  bool _isDraw = false;
  int _wins = 0;
  int _draws = 0;
  bool _botThinking = false;
  bool _playerStartsNext = true;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  static const _winLines = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  @override
  late TicTacToeState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  int _checkWinner(List<int> board) {
    for (final line in _winLines) {
      final v = board[line[0]];
      if (v != 0 && v == board[line[1]] && v == board[line[2]]) return v;
    }
    return 0;
  }

  bool _isBoardFull(List<int> board) {
    return !board.contains(0);
  }

  int _minimax(List<int> board, int depth, bool isMaximizing) {
    final winner = _checkWinner(board);
    if (winner == 2) return 10 - depth;
    if (winner == 1) return depth - 10;
    if (_isBoardFull(board)) return 0;

    if (isMaximizing) {
      var best = -1000;
      for (var i = 0; i < 9; i++) {
        if (board[i] == 0) {
          board[i] = 2;
          final val = _minimax(board, depth + 1, false);
          board[i] = 0;
          if (val > best) best = val;
        }
      }
      return best;
    } else {
      var best = 1000;
      for (var i = 0; i < 9; i++) {
        if (board[i] == 0) {
          board[i] = 1;
          final val = _minimax(board, depth + 1, true);
          board[i] = 0;
          if (val < best) best = val;
        }
      }
      return best;
    }
  }

  int _botMove(List<int> board) {
    var bestScore = -1000;
    var bestMove = -1;
    for (var i = 0; i < 9; i++) {
      if (board[i] == 0) {
        board[i] = 2;
        final score = _minimax(board, 0, false);
        board[i] = 0;
        if (score > bestScore) {
          bestScore = score;
          bestMove = i;
        }
      }
    }
    return bestMove;
  }

  @override
  void init() {
    _board = List.filled(9, 0);
    _currentPlayer = 1;
    _isDraw = false;
    _botThinking = false;
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _board = List.filled(9, 0);
    _currentPlayer = _playerStartsNext ? 1 : 2;
    _isDraw = false;
    _botThinking = false;
    _accumulatedTime = Duration.zero;
    _startTime = DateTime.now();
    _updateState(GameStatus.playing);
    if (_currentPlayer == 2) {
      _startAiTurn();
    }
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

  Future<void> _startAiTurn() async {
    if (state.status != GameStatus.playing) return;
    _botThinking = true;
    _updateState(GameStatus.playing);

    await Future.delayed(const Duration(milliseconds: 500));
    if (state.status != GameStatus.playing) return;

    final botIdx = _botMove(_board);
    if (botIdx >= 0) {
      _board[botIdx] = 2;
    }
    _botThinking = false;

    final botWinner = _checkWinner(_board);
    if (botWinner == 2) {
      _playerStartsNext = false;
      _tickElapsed();
      _updateState(GameStatus.lost);
      return;
    }
    if (_isBoardFull(_board)) {
      _draws++;
      _isDraw = true;
      _playerStartsNext = !_playerStartsNext;
      _tickElapsed();
      _updateState(GameStatus.lost);
      return;
    }

    _currentPlayer = 1;
    _updateState(GameStatus.playing);
  }

  Future<void> tapCell(int index) async {
    if (state.status != GameStatus.playing) return;
    if (_currentPlayer != 1) return;
    if (_board[index] != 0) return;
    if (_botThinking) return;

    _board[index] = 1;
    _updateState(GameStatus.playing);

    final winner = _checkWinner(_board);
    if (winner == 1) {
      _wins++;
      _playerStartsNext = true;
      _tickElapsed();
      _updateState(GameStatus.won);
      return;
    }
    if (_isBoardFull(_board)) {
      _draws++;
      _isDraw = true;
      _playerStartsNext = !_playerStartsNext;
      _tickElapsed();
      _updateState(GameStatus.lost);
      return;
    }

    _currentPlayer = 2;
    _botThinking = true;
    _updateState(GameStatus.playing);

    await Future.delayed(const Duration(milliseconds: 500));
    if (state.status != GameStatus.playing) return;

    final botIdx = _botMove(_board);
    if (botIdx >= 0) {
      _board[botIdx] = 2;
    }
    _botThinking = false;

    final botWinner = _checkWinner(_board);
    if (botWinner == 2) {
      _playerStartsNext = false;
      _tickElapsed();
      _updateState(GameStatus.lost);
      return;
    }
    if (_isBoardFull(_board)) {
      _draws++;
      _isDraw = true;
      _playerStartsNext = !_playerStartsNext;
      _tickElapsed();
      _updateState(GameStatus.lost);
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
    return _wins * 10 + _draws * 3;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = TicTacToeState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      board: List<int>.from(_board),
      currentPlayer: _currentPlayer,
      isDraw: _isDraw,
      playerStartsNext: _playerStartsNext,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'tictactoe',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'board': _board,
        'currentPlayer': _currentPlayer,
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'wins': _wins,
        'draws': _draws,
        'score': _calculateScore(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _board = List<int>.from(json['board'] as List);
    _currentPlayer = json['currentPlayer'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _wins = json['wins'] as int;
    _draws = json['draws'] as int;
    _updateState(GameStatus.idle);
  }
}
