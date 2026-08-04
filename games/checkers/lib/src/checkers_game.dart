import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'checkers_state.dart';

class CheckersGame extends GameInstance {
  static const int empty = 0;
  static const int redMan = 1;
  static const int redKing = 2;
  static const int blackMan = 3;
  static const int blackKing = 4;

  List<List<int>> _board = [];
  int _currentPlayer = 1;
  (int, int)? _selectedPiece;
  bool _mustJump = false;
  int _wins = 0;
  int _losses = 0;
  bool _botThinking = false;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  late CheckersState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  List<List<int>> _initBoard() {
    final board = List.generate(8, (_) => List.filled(8, 0));
    for (var r = 0; r < 3; r++) {
      for (var c = (r % 2 == 0 ? 1 : 0); c < 8; c += 2) {
        board[r][c] = blackMan;
      }
    }
    for (var r = 5; r < 8; r++) {
      for (var c = (r % 2 == 0 ? 1 : 0); c < 8; c += 2) {
        board[r][c] = redMan;
      }
    }
    return board;
  }

  bool _isInBounds(int r, int c) => r >= 0 && r < 8 && c >= 0 && c < 8;

  bool _isOwnPiece(int piece, int player) {
    if (player == 1) return piece == redMan || piece == redKing;
    return piece == blackMan || piece == blackKing;
  }

  bool _isOpponentPiece(int piece, int player) {
    if (player == 1) return piece == blackMan || piece == blackKing;
    return piece == redMan || piece == redKing;
  }

  bool _canMoveForward(int piece, int dr) {
    if (piece == redMan && dr >= 0) return false;
    if (piece == blackMan && dr <= 0) return false;
    return true;
  }

  List<List<(int, int)>> _getSimpleMoves(
    int row,
    int col,
    List<List<int>> board,
  ) {
    final piece = board[row][col];
    final moves = <List<(int, int)>>[];
    for (final dc in [-1, 1]) {
      for (final dr in [-1, 1]) {
        if (!_canMoveForward(piece, dr)) continue;
        final nr = row + dr;
        final nc = col + dc;
        if (_isInBounds(nr, nc) && board[nr][nc] == empty) {
          moves.add([(nr, nc)]);
        }
      }
    }
    return moves;
  }

  List<List<(int, int)>> _getJumpMoves(
    int row,
    int col,
    List<List<int>> board,
    Set<String> visited,
  ) {
    final allPaths = <List<(int, int)>>[];
    for (final dc in [-1, 1]) {
      for (final dr in [-1, 1]) {
        final nr = row + dr;
        final nc = col + dc;
        final jr = row + 2 * dr;
        final jc = col + 2 * dc;
        if (_isInBounds(jr, jc) &&
            _isInBounds(nr, nc) &&
            _isOpponentPiece(board[nr][nc], _currentPlayer) &&
            board[jr][jc] == empty) {
          final key = '$jr,$jc';
          if (visited.contains(key)) continue;
          final newBoard = board.map((r) => List<int>.from(r)).toList();
          newBoard[jr][jc] = newBoard[row][col];
          newBoard[row][col] = empty;
          newBoard[nr][nc] = empty;
          if ((newBoard[jr][jc] == redMan && jr == 0) ||
              (newBoard[jr][jc] == blackMan && jr == 7)) {
            newBoard[jr][jc] = newBoard[jr][jc] == redMan ? redKing : blackKing;
          }
          final newVisited = Set<String>.from(visited)..add(key);
          final subPaths = _getJumpMoves(jr, jc, newBoard, newVisited);
          if (subPaths.isEmpty) {
            allPaths.add([(jr, jc)]);
          } else {
            for (final sub in subPaths) {
              allPaths.add([(jr, jc), ...sub]);
            }
          }
        }
      }
    }
    return allPaths;
  }

  List<List<(int, int)>> _getAllMoves(int row, int col, List<List<int>> board) {
    final jumps = _getJumpMoves(row, col, board, {});
    if (jumps.isNotEmpty) return jumps;
    return _getSimpleMoves(row, col, board);
  }

  bool _hasAnyJumps(int player, List<List<int>> board) {
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        if (_isOwnPiece(board[r][c], player)) {
          if (_getJumpMoves(r, c, board, {}).isNotEmpty) return true;
        }
      }
    }
    return false;
  }

  void _applyMove(
    int fromR,
    int fromC,
    List<(int, int)> path,
    List<List<int>> board,
  ) {
    var r = fromR;
    var c = fromC;
    for (final (nr, nc) in path) {
      final dr = nr - r;
      final dc = nc - c;
      board[nr][nc] = board[r][c];
      board[r][c] = empty;
      if (dr.abs() == 2) {
        board[r + dr ~/ 2][c + dc ~/ 2] = empty;
      }
      r = nr;
      c = nc;
    }
    if (board[r][c] == redMan && r == 0) board[r][c] = redKing;
    if (board[r][c] == blackMan && r == 7) board[r][c] = blackKing;
  }

  (int, int) _countPieces(List<List<int>> board) {
    var red = 0;
    var black = 0;
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        if (board[r][c] == redMan || board[r][c] == redKing) red++;
        if (board[r][c] == blackMan || board[r][c] == blackKing) black++;
      }
    }
    return (red, black);
  }

  int _evaluateBoard(List<List<int>> board) {
    var score = 0;
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p == redMan) score += 10 + (7 - r);
        if (p == redKing) score += 30;
        if (p == blackMan) score -= 10 + r;
        if (p == blackKing) score -= 30;
      }
    }
    return score;
  }

  int _minimax(
    List<List<int>> board,
    int depth,
    bool isMaximizing,
    int alpha,
    int beta,
  ) {
    if (depth == 0) return _evaluateBoard(board);

    final (red, black) = _countPieces(board);
    if (red == 0) return -1000 + (4 - depth);
    if (black == 0) return 1000 - (4 - depth);

    if (isMaximizing) {
      var maxEval = -10000;
      final moves = _getAllPlayerMoves(2, board);
      if (moves.isEmpty) return _evaluateBoard(board);
      for (final move in moves) {
        final newBoard = board.map((r) => List<int>.from(r)).toList();
        _applyMove(move.$1, move.$2, move.$3, newBoard);
        final eval = _minimax(newBoard, depth - 1, false, alpha, beta);
        if (eval > maxEval) maxEval = eval;
        if (eval > alpha) alpha = eval;
        if (beta <= alpha) break;
      }
      return maxEval;
    } else {
      var minEval = 10000;
      final moves = _getAllPlayerMoves(1, board);
      if (moves.isEmpty) return _evaluateBoard(board);
      for (final move in moves) {
        final newBoard = board.map((r) => List<int>.from(r)).toList();
        _applyMove(move.$1, move.$2, move.$3, newBoard);
        final eval = _minimax(newBoard, depth - 1, true, alpha, beta);
        if (eval < minEval) minEval = eval;
        if (eval < beta) beta = eval;
        if (beta <= alpha) break;
      }
      return minEval;
    }
  }

  List<(int, int, List<(int, int)>)> _getAllPlayerMoves(
    int player,
    List<List<int>> board,
  ) {
    final moves = <(int, int, List<(int, int)>)>[];
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        if (_isOwnPiece(board[r][c], player)) {
          final mvs = _getAllMoves(r, c, board);
          for (final path in mvs) {
            moves.add((r, c, path));
          }
        }
      }
    }
    return moves;
  }

  (int, int, List<(int, int)>)? _bestMove(int player) {
    final moves = _getAllPlayerMoves(player, _board);
    if (moves.isEmpty) return null;
    var bestScore = player == 2 ? -10000 : 10000;
    (int, int, List<(int, int)>)? best;
    for (final move in moves) {
      final newBoard = _board.map((r) => List<int>.from(r)).toList();
      _applyMove(move.$1, move.$2, move.$3, newBoard);
      final score = _minimax(newBoard, 3, player != 2, -10000, 10000);
      if ((player == 2 && score > bestScore) ||
          (player == 1 && score < bestScore)) {
        bestScore = score;
        best = move;
      }
    }
    return best;
  }

  @override
  void init() {
    _board = _initBoard();
    _currentPlayer = 1;
    _selectedPiece = null;
    _mustJump = _hasAnyJumps(1, _board);
    _wins = 0;
    _losses = 0;
    _botThinking = false;
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _board = _initBoard();
    _currentPlayer = 1;
    _selectedPiece = null;
    _mustJump = _hasAnyJumps(1, _board);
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

  void selectPiece(int row, int col) {
    if (state.status != GameStatus.playing) return;
    if (_currentPlayer != 1) return;
    if (_botThinking) return;
    if (!_isOwnPiece(_board[row][col], 1)) return;

    final moves = _getAllMoves(row, col, _board);
    if (moves.isEmpty) return;

    if (_mustJump && _getJumpMoves(row, col, _board, {}).isEmpty) return;

    _selectedPiece = (row, col);
    _updateState(GameStatus.playing);
  }

  Future<void> movePiece(int toRow, int toCol) async {
    if (state.status != GameStatus.playing) return;
    if (_currentPlayer != 1) return;
    if (_selectedPiece == null) return;
    if (_botThinking) return;

    final (fromR, fromC) = _selectedPiece!;
    final moves = _getAllMoves(fromR, fromC, _board);
    List<(int, int)>? path;
    for (final p in moves) {
      if (p.last == (toRow, toCol)) {
        path = p;
        break;
      }
    }
    if (path == null) return;

    _applyMove(fromR, fromC, path, _board);
    _selectedPiece = null;

    final (red, black) = _countPieces(_board);
    if (black == 0) {
      _wins++;
      _tickElapsed();
      _updateState(GameStatus.won);
      return;
    }

    _currentPlayer = 2;
    _botThinking = true;
    _updateState(GameStatus.playing);
    await Future.delayed(const Duration(milliseconds: 300));

    final bm = _bestMove(2);
    if (bm != null) {
      _applyMove(bm.$1, bm.$2, bm.$3, _board);
    }
    _botThinking = false;

    final (red2, black2) = _countPieces(_board);
    if (red2 == 0) {
      _losses++;
      _tickElapsed();
      _updateState(GameStatus.lost);
      return;
    }

    _currentPlayer = 1;
    _mustJump = _hasAnyJumps(1, _board);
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
    return _wins * 50;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    final (red, black) = _countPieces(_board);
    state = CheckersState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      board: _board.map((r) => List<int>.from(r)).toList(),
      currentPlayer: _currentPlayer,
      selectedPiece: _selectedPiece,
      mustJump: _mustJump,
      redCount: red,
      blackCount: black,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'checkers',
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
    _selectedPiece = null;
    _mustJump = _hasAnyJumps(1, _board);
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
