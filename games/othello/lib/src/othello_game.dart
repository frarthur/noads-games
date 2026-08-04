import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import 'othello_state.dart';

class OthelloGame extends GameInstance {
  final int boardSize;
  late List<List<int>> _board;
  int _currentPlayer = 1;
  int _wins = 0;
  int _losses = 0;
  bool _botThinking = false;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  OthelloGame({required this.boardSize});

  @override
  late OthelloState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  static const _directions = [
    (-1, -1),
    (-1, 0),
    (-1, 1),
    (0, -1),
    (0, 1),
    (1, -1),
    (1, 0),
    (1, 1),
  ];

  List<List<int>> _initializeBoard() {
    final board = List.generate(boardSize, (_) => List.filled(boardSize, 0));
    final mid = boardSize ~/ 2;
    board[mid - 1][mid - 1] = 2;
    board[mid - 1][mid] = 1;
    board[mid][mid - 1] = 1;
    board[mid][mid] = 2;
    return board;
  }

  bool _isInBounds(int r, int c) =>
      r >= 0 && r < boardSize && c >= 0 && c < boardSize;

  List<(int, int, int, int)> _getFlips(
    int row,
    int col,
    int player,
    List<List<int>> board,
  ) {
    if (board[row][col] != 0) return [];
    final flips = <(int, int, int, int)>[];
    final opponent = player == 1 ? 2 : 1;
    for (final (dr, dc) in _directions) {
      var r = row + dr;
      var c = col + dc;
      final path = <(int, int)>[];
      while (_isInBounds(r, c) && board[r][c] == opponent) {
        path.add((r, c));
        r += dr;
        c += dc;
      }
      if (path.isNotEmpty && _isInBounds(r, c) && board[r][c] == player) {
        for (final (pr, pc) in path) {
          flips.add((pr, pc, dr, dc));
        }
      }
    }
    return flips;
  }

  List<(int, int)> _getValidMoves(int player, List<List<int>> board) {
    final moves = <(int, int)>[];
    for (var r = 0; r < boardSize; r++) {
      for (var c = 0; c < boardSize; c++) {
        if (_getFlips(r, c, player, board).isNotEmpty) {
          moves.add((r, c));
        }
      }
    }
    return moves;
  }

  (int, int) _countPieces(List<List<int>> board) {
    var black = 0;
    var white = 0;
    for (var r = 0; r < boardSize; r++) {
      for (var c = 0; c < boardSize; c++) {
        if (board[r][c] == 1) black++;
        if (board[r][c] == 2) white++;
      }
    }
    return (black, white);
  }

  int _evaluate(List<List<int>> board) {
    final moves = _getValidMoves(2, board);
    var flips = 0;
    for (final (r, c) in moves) {
      flips += _getFlips(r, c, 2, board).length;
    }
    final corners = [
      (0, 0),
      (0, boardSize - 1),
      (boardSize - 1, 0),
      (boardSize - 1, boardSize - 1),
    ];
    var cornerBonus = 0;
    for (final (r, c) in corners) {
      if (board[r][c] == 2) cornerBonus += 10;
      if (board[r][c] == 1) cornerBonus -= 10;
    }
    return flips + cornerBonus;
  }

  (int, int) _bestAiMove() {
    final moves = _getValidMoves(2, _board);
    if (moves.isEmpty) return (-1, -1);
    var bestScore = -1;
    var bestMove = moves.first;
    for (final (r, c) in moves) {
      final newBoard = _board.map((row) => List<int>.from(row)).toList();
      final flips = _getFlips(r, c, 2, newBoard);
      newBoard[r][c] = 2;
      for (final (fr, fc, _, _) in flips) {
        newBoard[fr][fc] = 2;
      }
      final score = _evaluate(newBoard);
      if (score > bestScore) {
        bestScore = score;
        bestMove = (r, c);
      }
    }
    return bestMove;
  }

  @override
  void init() {
    _board = _initializeBoard();
    _currentPlayer = 1;
    _wins = 0;
    _losses = 0;
    _botThinking = false;
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _board = _initializeBoard();
    _currentPlayer = 1;
    _botThinking = false;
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

  Future<void> placePiece(int row, int col) async {
    if (state.status != GameStatus.playing) return;
    if (_currentPlayer != 1) return;
    if (_botThinking) return;

    final flips = _getFlips(row, col, 1, _board);
    if (flips.isEmpty) return;

    _board[row][col] = 1;
    for (final (fr, fc, _, _) in flips) {
      _board[fr][fc] = 1;
    }
    _updateState(GameStatus.playing);

    final (black, white) = _countPieces(_board);
    if (_isGameOver()) {
      _tickElapsed();
      if (black > white) {
        _wins++;
        _updateState(GameStatus.won);
      } else if (white > black) {
        _losses++;
        _updateState(GameStatus.lost);
      } else {
        _updateState(GameStatus.won);
      }
      return;
    }

    _currentPlayer = 2;
    _botThinking = true;
    _updateState(GameStatus.playing);
    await Future.delayed(const Duration(milliseconds: 300));

    final aiMoves = _getValidMoves(2, _board);
    if (aiMoves.isNotEmpty) {
      final (br, bc) = _bestAiMove();
      if (br >= 0) {
        final aiFlips = _getFlips(br, bc, 2, _board);
        _board[br][bc] = 2;
        for (final (fr, fc, _, _) in aiFlips) {
          _board[fr][fc] = 2;
        }
      }
    }
    _botThinking = false;
    _currentPlayer = 1;

    final (finalBlack, finalWhite) = _countPieces(_board);
    if (_isGameOver()) {
      _tickElapsed();
      if (finalBlack > finalWhite) {
        _wins++;
        _updateState(GameStatus.won);
      } else if (finalWhite > finalBlack) {
        _losses++;
        _updateState(GameStatus.lost);
      } else {
        _updateState(GameStatus.won);
      }
      return;
    }

    final playerMoves = _getValidMoves(1, _board);
    if (playerMoves.isEmpty) {
      _currentPlayer = 2;
      _updateState(GameStatus.playing);
      placeAiMove();
    } else {
      _updateState(GameStatus.playing);
    }
  }

  Future<void> placeAiMove() async {
    final aiMoves = _getValidMoves(2, _board);
    if (aiMoves.isEmpty) {
      final (black, white) = _countPieces(_board);
      _tickElapsed();
      if (black > white) {
        _wins++;
        _updateState(GameStatus.won);
      } else if (white > black) {
        _losses++;
        _updateState(GameStatus.lost);
      } else {
        _updateState(GameStatus.won);
      }
      return;
    }
    _botThinking = true;
    _updateState(GameStatus.playing);
    await Future.delayed(const Duration(milliseconds: 300));

    final (br, bc) = _bestAiMove();
    if (br >= 0) {
      final flips = _getFlips(br, bc, 2, _board);
      _board[br][bc] = 2;
      for (final (fr, fc, _, _) in flips) {
        _board[fr][fc] = 2;
      }
    }
    _botThinking = false;
    _currentPlayer = 1;

    final playerMoves = _getValidMoves(1, _board);
    if (playerMoves.isEmpty) {
      final (black, white) = _countPieces(_board);
      _tickElapsed();
      if (black > white) {
        _wins++;
        _updateState(GameStatus.won);
      } else if (white > black) {
        _losses++;
        _updateState(GameStatus.lost);
      } else {
        _updateState(GameStatus.won);
      }
    } else {
      _updateState(GameStatus.playing);
    }
  }

  bool _isGameOver() {
    return _getValidMoves(1, _board).isEmpty &&
        _getValidMoves(2, _board).isEmpty;
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  int _calculateScore() {
    final (black, white) = _countPieces(_board);
    return _wins * 30 + max(0, black - white);
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    final validMoves = _getValidMoves(_currentPlayer, _board);
    final (black, white) = _countPieces(_board);
    state = OthelloState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      board: _board.map((r) => List<int>.from(r)).toList(),
      currentPlayer: _currentPlayer,
      validMoves: validMoves,
      blackCount: black,
      whiteCount: white,
      boardSize: boardSize,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'othello',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'board': _board,
        'currentPlayer': _currentPlayer,
        'wins': _wins,
        'losses': _losses,
        'elapsedMs': _accumulatedTime.inMilliseconds,
        'score': _calculateScore(),
      },
    );
  }

  @override
  Future<void> load(SaveData data) async {
    final json = data.data;
    _board = (json['board'] as List).map((r) => List<int>.from(r)).toList();
    _currentPlayer = json['currentPlayer'] as int;
    _wins = json['wins'] as int;
    _losses = json['losses'] as int;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
