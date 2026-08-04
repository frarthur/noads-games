import 'dart:async';

import 'package:game_engine/game_engine.dart';

import 'chess_state.dart';

class ChessGame extends GameInstance {
  static const int empty = 0;
  static const int whitePawn = 1;
  static const int whiteKnight = 2;
  static const int whiteBishop = 3;
  static const int whiteRook = 4;
  static const int whiteQueen = 5;
  static const int whiteKing = 6;
  static const int blackPawn = -1;
  static const int blackKnight = -2;
  static const int blackBishop = -3;
  static const int blackRook = -4;
  static const int blackQueen = -5;
  static const int blackKing = -6;

  List<List<int>> _board = [];
  int _currentPlayer = 1;
  (int, int)? _selectedPiece;
  List<(int, int)> _legalMoves = [];
  bool _isCheck = false;
  bool _isCheckmate = false;
  bool _isStalemate = false;
  int _wins = 0;
  int _losses = 0;
  bool _botThinking = false;
  String _moveHistory = '';

  bool _whiteCanCastleKingside = true;
  bool _whiteCanCastleQueenside = true;
  bool _blackCanCastleKingside = true;
  bool _blackCanCastleQueenside = true;
  (int, int)? _enPassantTarget;

  final StreamController<GameState> _stateController =
      StreamController<GameState>.broadcast();

  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _accumulatedTime = Duration.zero;

  @override
  late ChessState state;

  @override
  Stream<GameState> get stateStream => _stateController.stream;

  bool _isWhite(int piece) => piece > 0;
  bool _isBlack(int piece) => piece < 0;
  bool _isOpponent(int p1, int p2) =>
      (_isWhite(p1) && _isBlack(p2)) || (_isBlack(p1) && _isWhite(p2));

  List<List<int>> _initBoard() {
    return [
      [
        blackRook,
        blackKnight,
        blackBishop,
        blackQueen,
        blackKing,
        blackBishop,
        blackKnight,
        blackRook,
      ],
      [
        blackPawn,
        blackPawn,
        blackPawn,
        blackPawn,
        blackPawn,
        blackPawn,
        blackPawn,
        blackPawn,
      ],
      [0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0],
      [
        whitePawn,
        whitePawn,
        whitePawn,
        whitePawn,
        whitePawn,
        whitePawn,
        whitePawn,
        whitePawn,
      ],
      [
        whiteRook,
        whiteKnight,
        whiteBishop,
        whiteQueen,
        whiteKing,
        whiteBishop,
        whiteKnight,
        whiteRook,
      ],
    ];
  }

  List<(int, int)> _pawnMoves(int row, int col, List<List<int>> board) {
    final moves = <(int, int)>[];
    final piece = board[row][col];
    final dir = _isWhite(piece) ? -1 : 1;
    final startRow = _isWhite(piece) ? 6 : 1;

    if (row + dir >= 0 && row + dir < 8 && board[row + dir][col] == 0) {
      moves.add((row + dir, col));
      if (row == startRow && board[row + 2 * dir][col] == 0) {
        moves.add((row + 2 * dir, col));
      }
    }

    for (final dc in [-1, 1]) {
      if (row + dir >= 0 && row + dir < 8 && col + dc >= 0 && col + dc < 8) {
        if (_isOpponent(piece, board[row + dir][col + dc])) {
          moves.add((row + dir, col + dc));
        }
        if (_enPassantTarget != null &&
            _enPassantTarget == (row + dir, col + dc)) {
          moves.add((row + dir, col + dc));
        }
      }
    }

    return moves;
  }

  List<(int, int)> _knightMoves(int row, int col, List<List<int>> board) {
    final moves = <(int, int)>[];
    final piece = board[row][col];
    final deltas = [
      (-2, -1),
      (-2, 1),
      (-1, -2),
      (-1, 2),
      (1, -2),
      (1, 2),
      (2, -1),
      (2, 1),
    ];
    for (final (dr, dc) in deltas) {
      final nr = row + dr;
      final nc = col + dc;
      if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
        if (board[nr][nc] == 0 || _isOpponent(piece, board[nr][nc])) {
          moves.add((nr, nc));
        }
      }
    }
    return moves;
  }

  List<(int, int)> _bishopMoves(int row, int col, List<List<int>> board) {
    final moves = <(int, int)>[];
    final piece = board[row][col];
    for (final (dr, dc) in [(-1, -1), (-1, 1), (1, -1), (1, 1)]) {
      for (var i = 1; i < 8; i++) {
        final nr = row + dr * i;
        final nc = col + dc * i;
        if (nr < 0 || nr >= 8 || nc < 0 || nc >= 8) break;
        if (board[nr][nc] == 0) {
          moves.add((nr, nc));
        } else if (_isOpponent(piece, board[nr][nc])) {
          moves.add((nr, nc));
          break;
        } else {
          break;
        }
      }
    }
    return moves;
  }

  List<(int, int)> _rookMoves(int row, int col, List<List<int>> board) {
    final moves = <(int, int)>[];
    final piece = board[row][col];
    for (final (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)]) {
      for (var i = 1; i < 8; i++) {
        final nr = row + dr * i;
        final nc = col + dc * i;
        if (nr < 0 || nr >= 8 || nc < 0 || nc >= 8) break;
        if (board[nr][nc] == 0) {
          moves.add((nr, nc));
        } else if (_isOpponent(piece, board[nr][nc])) {
          moves.add((nr, nc));
          break;
        } else {
          break;
        }
      }
    }
    return moves;
  }

  List<(int, int)> _queenMoves(int row, int col, List<List<int>> board) {
    return _bishopMoves(row, col, board) + _rookMoves(row, col, board);
  }

  List<(int, int)> _kingMoves(int row, int col, List<List<int>> board) {
    final moves = <(int, int)>[];
    final piece = board[row][col];
    for (final dr in [-1, 0, 1]) {
      for (final dc in [-1, 0, 1]) {
        if (dr == 0 && dc == 0) continue;
        final nr = row + dr;
        final nc = col + dc;
        if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
          if (board[nr][nc] == 0 || _isOpponent(piece, board[nr][nc])) {
            moves.add((nr, nc));
          }
        }
      }
    }

    if (_isWhite(piece) &&
        _whiteCanCastleKingside &&
        board[7][5] == 0 &&
        board[7][6] == 0 &&
        board[7][7] == whiteRook) {
      if (!_isSquareAttacked(7, 4, 1, board) &&
          !_isSquareAttacked(7, 5, 1, board) &&
          !_isSquareAttacked(7, 6, 1, board)) {
        moves.add((7, 6));
      }
    }
    if (_isWhite(piece) &&
        _whiteCanCastleQueenside &&
        board[7][3] == 0 &&
        board[7][2] == 0 &&
        board[7][1] == 0 &&
        board[7][0] == whiteRook) {
      if (!_isSquareAttacked(7, 4, 1, board) &&
          !_isSquareAttacked(7, 3, 1, board) &&
          !_isSquareAttacked(7, 2, 1, board)) {
        moves.add((7, 2));
      }
    }
    if (!_isWhite(piece) &&
        _blackCanCastleKingside &&
        board[0][5] == 0 &&
        board[0][6] == 0 &&
        board[0][7] == blackRook) {
      if (!_isSquareAttacked(0, 4, -1, board) &&
          !_isSquareAttacked(0, 5, -1, board) &&
          !_isSquareAttacked(0, 6, -1, board)) {
        moves.add((0, 6));
      }
    }
    if (!_isWhite(piece) &&
        _blackCanCastleQueenside &&
        board[0][3] == 0 &&
        board[0][2] == 0 &&
        board[0][1] == 0 &&
        board[0][0] == blackRook) {
      if (!_isSquareAttacked(0, 4, -1, board) &&
          !_isSquareAttacked(0, 3, -1, board) &&
          !_isSquareAttacked(0, 2, -1, board)) {
        moves.add((0, 2));
      }
    }
    return moves;
  }

  List<(int, int)> _getPieceMoves(int row, int col, List<List<int>> board) {
    final piece = board[row][col].abs();
    switch (piece) {
      case 1:
        return _pawnMoves(row, col, board);
      case 2:
        return _knightMoves(row, col, board);
      case 3:
        return _bishopMoves(row, col, board);
      case 4:
        return _rookMoves(row, col, board);
      case 5:
        return _queenMoves(row, col, board);
      case 6:
        return _kingMoves(row, col, board);
      default:
        return [];
    }
  }

  (int, int)? _findKing(int player, List<List<int>> board) {
    final kingVal = player == 1 ? whiteKing : blackKing;
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        if (board[r][c] == kingVal) return (r, c);
      }
    }
    return null;
  }

  bool _isSquareAttacked(
    int row,
    int col,
    int byPlayer,
    List<List<int>> board,
  ) {
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        final piece = board[r][c];
        if (piece == 0) {
          continue;
        }
        if ((byPlayer == 1 && !_isWhite(piece)) ||
            (byPlayer == -1 && !_isBlack(piece))) {
          continue;
        }
        final moves = _getPieceMoves(r, c, board);
        if (moves.any((m) => m.$1 == row && m.$2 == col)) {
          return true;
        }
      }
    }
    return false;
  }

  bool _isInCheck(int player, List<List<int>> board) {
    final king = _findKing(player, board);
    if (king == null) return false;
    final opponent = player == 1 ? -1 : 1;
    return _isSquareAttacked(king.$1, king.$2, opponent, board);
  }

  List<(int, int)> _getLegalMoves(
    int row,
    int col,
    List<List<int>> board,
    int player,
  ) {
    final pieceMoves = _getPieceMoves(row, col, board);
    final legal = <(int, int)>[];
    for (final (nr, nc) in pieceMoves) {
      final newBoard = board.map((r) => List<int>.from(r)).toList();
      _applyMoveDirect(newBoard, row, col, nr, nc);
      if (!_isInCheck(player, newBoard)) {
        legal.add((nr, nc));
      }
    }
    return legal;
  }

  void _applyMoveDirect(
    List<List<int>> board,
    int fromR,
    int fromC,
    int toR,
    int toC,
  ) {
    final piece = board[fromR][fromC];
    board[toR][toC] = piece;
    board[fromR][fromC] = 0;

    if (piece == whiteKing && fromC == 4 && toC == 6) {
      board[7][5] = whiteRook;
      board[7][7] = 0;
    }
    if (piece == whiteKing && fromC == 4 && toC == 2) {
      board[7][3] = whiteRook;
      board[7][0] = 0;
    }
    if (piece == blackKing && fromC == 4 && toC == 6) {
      board[0][5] = blackRook;
      board[0][7] = 0;
    }
    if (piece == blackKing && fromC == 4 && toC == 2) {
      board[0][3] = blackRook;
      board[0][0] = 0;
    }

    if (piece == whitePawn && toR == 0) board[toR][toC] = whiteQueen;
    if (piece == blackPawn && toR == 7) board[toR][toC] = blackQueen;

    if ((piece == whitePawn || piece == blackPawn) &&
        _enPassantTarget != null &&
        toR == _enPassantTarget!.$1 &&
        toC == _enPassantTarget!.$2) {
      final capturedRow = _isWhite(piece) ? toR + 1 : toR - 1;
      board[capturedRow][toC] = 0;
    }
  }

  void _updateCastlingRights(int fromR, int fromC, int toR, int toC) {
    final piece = _board[fromR][fromC];
    if (piece == whiteKing) {
      _whiteCanCastleKingside = false;
      _whiteCanCastleQueenside = false;
    }
    if (piece == blackKing) {
      _blackCanCastleKingside = false;
      _blackCanCastleQueenside = false;
    }
    if (piece == whiteRook && fromR == 7 && fromC == 0)
      _whiteCanCastleQueenside = false;
    if (piece == whiteRook && fromR == 7 && fromC == 7)
      _whiteCanCastleKingside = false;
    if (piece == blackRook && fromR == 0 && fromC == 0)
      _blackCanCastleQueenside = false;
    if (piece == blackRook && fromR == 0 && fromC == 7)
      _blackCanCastleKingside = false;
    if (toR == 0 && toC == 0) _blackCanCastleQueenside = false;
    if (toR == 0 && toC == 7) _blackCanCastleKingside = false;
    if (toR == 7 && toC == 0) _whiteCanCastleQueenside = false;
    if (toR == 7 && toC == 7) _whiteCanCastleKingside = false;
  }

  void _updateEnPassant(int fromR, int fromC, int toR, int toC) {
    final piece = _board[fromR][fromC];
    if ((piece == whitePawn || piece == blackPawn) &&
        (fromR - toR).abs() == 2) {
      _enPassantTarget = ((fromR + toR) ~/ 2, fromC);
    } else {
      _enPassantTarget = null;
    }
  }

  List<((int, int), (int, int))> _getAllPlayerMoves(int player) {
    final moves = <((int, int), (int, int))>[];
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        final piece = _board[r][c];
        if ((player == 1 && !_isWhite(piece)) ||
            (player == -1 && !_isBlack(piece)) ||
            piece == 0) {
          continue;
        }
        final legal = _getLegalMoves(r, c, _board, player);
        for (final (nr, nc) in legal) {
          moves.add(((r, c), (nr, nc)));
        }
      }
    }
    return moves;
  }

  int _pieceValue(int piece) {
    switch (piece.abs()) {
      case 1:
        return 100;
      case 2:
        return 320;
      case 3:
        return 330;
      case 4:
        return 500;
      case 5:
        return 900;
      case 6:
        return 20000;
      default:
        return 0;
    }
  }

  static const List<List<int>> _pawnTable = [
    [0, 0, 0, 0, 0, 0, 0, 0],
    [50, 50, 50, 50, 50, 50, 50, 50],
    [10, 10, 20, 30, 30, 20, 10, 10],
    [5, 5, 10, 25, 25, 10, 5, 5],
    [0, 0, 0, 20, 20, 0, 0, 0],
    [5, -5, -10, 0, 0, -10, -5, 5],
    [5, 10, 10, -20, -20, 10, 10, 5],
    [0, 0, 0, 0, 0, 0, 0, 0],
  ];

  static const List<List<int>> _knightTable = [
    [-50, -40, -30, -30, -30, -30, -40, -50],
    [-40, -20, 0, 0, 0, 0, -20, -40],
    [-30, 0, 10, 15, 15, 10, 0, -30],
    [-30, 5, 15, 20, 20, 15, 5, -30],
    [-30, 0, 15, 20, 20, 15, 0, -30],
    [-30, 5, 10, 15, 15, 10, 5, -30],
    [-40, -20, 0, 5, 5, 0, -20, -40],
    [-50, -40, -30, -30, -30, -30, -40, -50],
  ];

  static const List<List<int>> _bishopTable = [
    [-20, -10, -10, -10, -10, -10, -10, -20],
    [-10, 0, 0, 0, 0, 0, 0, -10],
    [-10, 0, 10, 10, 10, 10, 0, -10],
    [-10, 5, 5, 10, 10, 5, 5, -10],
    [-10, 0, 10, 10, 10, 10, 0, -10],
    [-10, 10, 10, 10, 10, 10, 10, -10],
    [-10, 5, 0, 0, 0, 0, 5, -10],
    [-20, -10, -10, -10, -10, -10, -10, -20],
  ];

  static const List<List<int>> _kingTable = [
    [-30, -40, -40, -50, -50, -40, -40, -30],
    [-30, -40, -40, -50, -50, -40, -40, -30],
    [-30, -40, -40, -50, -50, -40, -40, -30],
    [-30, -40, -40, -50, -50, -40, -40, -30],
    [-20, -30, -30, -40, -40, -30, -30, -20],
    [-10, -20, -20, -20, -20, -20, -20, -10],
    [20, 20, 0, 0, 0, 0, 20, 20],
    [20, 30, 10, 0, 0, 10, 30, 20],
  ];

  int _positionalValue(int piece, int row, int col) {
    final absPiece = piece.abs();
    final r = piece > 0 ? 7 - row : row;
    switch (absPiece) {
      case 1:
        return _pawnTable[r][col];
      case 2:
        return _knightTable[r][col];
      case 3:
        return _bishopTable[r][col];
      case 6:
        return _kingTable[r][col];
      default:
        return 0;
    }
  }

  int _evaluateBoard(List<List<int>> board) {
    var score = 0;
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        final piece = board[r][c];
        if (piece == 0) continue;
        final material = _pieceValue(piece);
        final positional = _positionalValue(piece, r, c);
        if (_isWhite(piece)) {
          score += material + positional;
        } else {
          score -= material + positional;
        }
      }
    }
    return score;
  }

  void _simulateMoveOnBoard(
    List<List<int>> board,
    List<List<int>> newBoard,
    int fromR,
    int fromC,
    int toR,
    int toC,
    int? epTargetR,
    int? epTargetC,
    bool wck,
    bool wcq,
    bool bck,
    bool bcq,
  ) {
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        newBoard[r][c] = board[r][c];
      }
    }

    final piece = newBoard[fromR][fromC];
    newBoard[toR][toC] = piece;
    newBoard[fromR][fromC] = 0;

    if (piece == whiteKing && fromC == 4 && toC == 6) {
      newBoard[7][5] = whiteRook;
      newBoard[7][7] = 0;
    }
    if (piece == whiteKing && fromC == 4 && toC == 2) {
      newBoard[7][3] = whiteRook;
      newBoard[7][0] = 0;
    }
    if (piece == blackKing && fromC == 4 && toC == 6) {
      newBoard[0][5] = blackRook;
      newBoard[0][7] = 0;
    }
    if (piece == blackKing && fromC == 4 && toC == 2) {
      newBoard[0][3] = blackRook;
      newBoard[0][0] = 0;
    }

    if (piece == whitePawn && toR == 0) newBoard[toR][toC] = whiteQueen;
    if (piece == blackPawn && toR == 7) newBoard[toR][toC] = blackQueen;

    if ((piece == whitePawn || piece == blackPawn) &&
        epTargetR != null &&
        epTargetC != null &&
        toR == epTargetR &&
        toC == epTargetC) {
      final capturedRow = _isWhite(piece) ? toR + 1 : toR - 1;
      newBoard[capturedRow][toC] = 0;
    }
  }

  (int?, int?) _simEnPassant(int fromR, int fromC, int toR, int toC, int piece, int? oldEpR, int? oldEpC) {
    if ((piece == whitePawn || piece == blackPawn) && (fromR - toR).abs() == 2) {
      return ((fromR + toR) ~/ 2, fromC);
    }
    return (null, null);
  }

  (bool, bool, bool, bool) _simCastlingRights(
    int piece, int fromR, int fromC, int toR, int toC,
    bool wck, bool wcq, bool bck, bool bcq,
  ) {
    if (piece == whiteKing) { wck = false; wcq = false; }
    if (piece == blackKing) { bck = false; bcq = false; }
    if (piece == whiteRook && fromR == 7 && fromC == 0) { wcq = false; }
    if (piece == whiteRook && fromR == 7 && fromC == 7) { wck = false; }
    if (piece == blackRook && fromR == 0 && fromC == 0) { bcq = false; }
    if (piece == blackRook && fromR == 0 && fromC == 7) { bck = false; }
    if (toR == 0 && toC == 0) { bcq = false; }
    if (toR == 0 && toC == 7) { bck = false; }
    if (toR == 7 && toC == 0) { wcq = false; }
    if (toR == 7 && toC == 7) { wck = false; }
    return (wck, wcq, bck, bcq);
  }

  List<(int, int)> _getLegalMovesSim(
    int row,
    int col,
    List<List<int>> board,
    int player,
    int? epR,
    int? epC,
    bool wck,
    bool wcq,
    bool bck,
    bool bcq,
  ) {
    final oldEp = _enPassantTarget;
    final oldWck = _whiteCanCastleKingside;
    final oldWcq = _whiteCanCastleQueenside;
    final oldBck = _blackCanCastleKingside;
    final oldBcq = _blackCanCastleQueenside;

    _enPassantTarget = (epR != null && epC != null) ? (epR, epC) : null;
    _whiteCanCastleKingside = wck;
    _whiteCanCastleQueenside = wcq;
    _blackCanCastleKingside = bck;
    _blackCanCastleQueenside = bcq;

    final moves = _getLegalMoves(row, col, board, player);

    _enPassantTarget = oldEp;
    _whiteCanCastleKingside = oldWck;
    _whiteCanCastleQueenside = oldWcq;
    _blackCanCastleKingside = oldBck;
    _blackCanCastleQueenside = oldBcq;

    return moves;
  }

  int _minimax(
    List<List<int>> board,
    int depth,
    bool isMaximizing,
    int alpha,
    int beta,
    int? epR,
    int? epC,
    bool wck,
    bool wcq,
    bool bck,
    bool bcq,
  ) {
    if (depth == 0) return _evaluateBoard(board);

    if (isMaximizing) {
      var maxEval = -1000000;
      for (var r = 0; r < 8; r++) {
        for (var c = 0; c < 8; c++) {
          final p = board[r][c];
          if (!_isBlack(p)) continue;
          final legal = _getLegalMovesSim(r, c, board, -1, epR, epC, wck, wcq, bck, bcq);
          for (final (nr, nc) in legal) {
            final newBoard = List.generate(8, (_) => List.filled(8, 0));
            _simulateMoveOnBoard(board, newBoard, r, c, nr, nc, epR, epC, wck, wcq, bck, bcq);
            final newEp = _simEnPassant(r, c, nr, nc, p, epR, epC);
            final newCr = _simCastlingRights(p, r, c, nr, nc, wck, wcq, bck, bcq);
            final eval = _minimax(newBoard, depth - 1, false, alpha, beta,
              newEp.$1, newEp.$2, newCr.$1, newCr.$2, newCr.$3, newCr.$4);
            if (eval > maxEval) maxEval = eval;
            if (eval > alpha) alpha = eval;
            if (beta <= alpha) break;
          }
          if (beta <= alpha) break;
        }
        if (beta <= alpha) break;
      }
      return maxEval;
    } else {
      var minEval = 1000000;
      for (var r = 0; r < 8; r++) {
        for (var c = 0; c < 8; c++) {
          final p = board[r][c];
          if (!_isWhite(p)) continue;
          final legal = _getLegalMovesSim(r, c, board, 1, epR, epC, wck, wcq, bck, bcq);
          for (final (nr, nc) in legal) {
            final newBoard = List.generate(8, (_) => List.filled(8, 0));
            _simulateMoveOnBoard(board, newBoard, r, c, nr, nc, epR, epC, wck, wcq, bck, bcq);
            final newEp = _simEnPassant(r, c, nr, nc, p, epR, epC);
            final newCr = _simCastlingRights(p, r, c, nr, nc, wck, wcq, bck, bcq);
            final eval = _minimax(newBoard, depth - 1, true, alpha, beta,
              newEp.$1, newEp.$2, newCr.$1, newCr.$2, newCr.$3, newCr.$4);
            if (eval < minEval) minEval = eval;
            if (eval < beta) beta = eval;
            if (beta <= alpha) break;
          }
          if (beta <= alpha) break;
        }
        if (beta <= alpha) break;
      }
      return minEval;
    }
  }

  ((int, int), (int, int)) _bestAiMove() {
    final allMoves = _getAllPlayerMoves(-1);
    var bestScore = -1000000;
    ((int, int), (int, int)) best = allMoves.first;

    for (final (from, to) in allMoves) {
      final savedEp = _enPassantTarget;
      final savedWck = _whiteCanCastleKingside;
      final savedWcq = _whiteCanCastleQueenside;
      final savedBck = _blackCanCastleKingside;
      final savedBcq = _blackCanCastleQueenside;

      final simBoard = List.generate(8, (_) => List.filled(8, 0));
      _simulateMoveOnBoard(
        _board, simBoard, from.$1, from.$2, to.$1, to.$2,
        savedEp?.$1, savedEp?.$2, savedWck, savedWcq, savedBck, savedBcq,
      );
      final piece = _board[from.$1][from.$2];
      final newEp = _simEnPassant(from.$1, from.$2, to.$1, to.$2, piece,
        savedEp?.$1, savedEp?.$2);
      final newCr = _simCastlingRights(piece, from.$1, from.$2, to.$1, to.$2,
        savedWck, savedWcq, savedBck, savedBcq);

      final score = _minimax(simBoard, 2, false, -1000000, 1000000,
        newEp.$1, newEp.$2, newCr.$1, newCr.$2, newCr.$3, newCr.$4);

      _enPassantTarget = savedEp;
      _whiteCanCastleKingside = savedWck;
      _whiteCanCastleQueenside = savedWcq;
      _blackCanCastleKingside = savedBck;
      _blackCanCastleQueenside = savedBcq;

      if (score > bestScore) {
        bestScore = score;
        best = (from, to);
      }
    }
    return best;
  }

  @override
  void init() {
    _board = _initBoard();
    _currentPlayer = 1;
    _selectedPiece = null;
    _legalMoves = [];
    _isCheck = false;
    _isCheckmate = false;
    _isStalemate = false;
    _wins = 0;
    _losses = 0;
    _botThinking = false;
    _moveHistory = '';
    _whiteCanCastleKingside = true;
    _whiteCanCastleQueenside = true;
    _blackCanCastleKingside = true;
    _blackCanCastleQueenside = true;
    _enPassantTarget = null;
    _accumulatedTime = Duration.zero;
    _updateState(GameStatus.idle);
  }

  @override
  void start() {
    _board = _initBoard();
    _currentPlayer = 1;
    _selectedPiece = null;
    _legalMoves = [];
    _isCheck = false;
    _isCheckmate = false;
    _isStalemate = false;
    _botThinking = false;
    _moveHistory = '';
    _whiteCanCastleKingside = true;
    _whiteCanCastleQueenside = true;
    _blackCanCastleKingside = true;
    _blackCanCastleQueenside = true;
    _enPassantTarget = null;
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
    if (_board[row][col] == 0) return;
    if (!_isWhite(_board[row][col])) return;

    _selectedPiece = (row, col);
    _legalMoves = _getLegalMoves(row, col, _board, 1);
    _updateState(GameStatus.playing);
  }

  void deselectPiece() {
    if (state.status != GameStatus.playing) return;
    if (_selectedPiece == null) return;
    _selectedPiece = null;
    _legalMoves = [];
    _updateState(GameStatus.playing);
  }

  Future<void> movePiece(int toRow, int toCol) async {
    if (state.status != GameStatus.playing) return;
    if (_currentPlayer != 1) return;
    if (_selectedPiece == null) return;
    if (_botThinking) return;

    if (!_legalMoves.any((m) => m.$1 == toRow && m.$2 == toCol)) return;
    final (fromR, fromC) = _selectedPiece!;

    final pieceNotation = _pieceToNotation(_board[fromR][fromC]);
    _moveHistory +=
        '$pieceNotation${String.fromCharCode(97 + fromC)}${8 - fromR}'
        '${String.fromCharCode(97 + toCol)}${8 - toRow} ';

    _updateEnPassant(fromR, fromC, toRow, toCol);
    _updateCastlingRights(fromR, fromC, toRow, toCol);
    _applyMoveDirect(_board, fromR, fromC, toRow, toCol);
    _selectedPiece = null;
    _legalMoves = [];

    if (_isInCheck(-1, _board)) {
      _isCheck = true;
    } else {
      _isCheck = false;
    }

    final aiMoves = _getAllPlayerMoves(-1);
    if (aiMoves.isEmpty) {
      _tickElapsed();
      if (_isCheck) {
        _wins++;
        _isCheckmate = true;
        _updateState(GameStatus.won);
      } else {
        _isStalemate = true;
        _updateState(GameStatus.won);
      }
      return;
    }

    _currentPlayer = -1;
    _botThinking = true;
    _updateState(GameStatus.playing);
    await Future.delayed(const Duration(milliseconds: 300));

    final aiMove = _bestAiMove();
    final (aiFrom, aiTo) = aiMove;
    final aiPiece = _board[aiFrom.$1][aiFrom.$2];
    final aiNotation = _pieceToNotation(aiPiece);
    _moveHistory +=
        '$aiNotation${String.fromCharCode(97 + aiFrom.$2)}${8 - aiFrom.$1}'
        '${String.fromCharCode(97 + aiTo.$2)}${8 - aiTo.$1} ';

    _updateCastlingRights(aiFrom.$1, aiFrom.$2, aiTo.$1, aiTo.$2);
    _applyMoveDirect(_board, aiFrom.$1, aiFrom.$2, aiTo.$1, aiTo.$2);

    _botThinking = false;
    _currentPlayer = 1;

    if (_isInCheck(1, _board)) {
      _isCheck = true;
    } else {
      _isCheck = false;
    }

    final playerMoves = _getAllPlayerMoves(1);
    if (playerMoves.isEmpty) {
      _tickElapsed();
      if (_isCheck) {
        _losses++;
        _isCheckmate = true;
        _updateState(GameStatus.lost);
      } else {
        _isStalemate = true;
        _updateState(GameStatus.won);
      }
      return;
    }

    _updateState(GameStatus.playing);
  }

  String _pieceToNotation(int piece) {
    switch (piece.abs()) {
      case 2:
        return 'N';
      case 3:
        return 'B';
      case 4:
        return 'R';
      case 5:
        return 'Q';
      case 6:
        return 'K';
      default:
        return '';
    }
  }

  void _tickElapsed() {
    final now = DateTime.now();
    if (_startTime != null) {
      _accumulatedTime = _accumulatedTime + now.difference(_startTime!);
      _startTime = now;
    }
  }

  int _calculateScore() {
    return _wins * 100;
  }

  void _updateState(GameStatus status) {
    _tickElapsed();
    state = ChessState(
      status: status,
      score: _calculateScore(),
      elapsedTime: _accumulatedTime,
      board: _board.map((r) => List<int>.from(r)).toList(),
      currentPlayer: _currentPlayer,
      selectedPiece: _selectedPiece,
      legalMoves: List<(int, int)>.from(_legalMoves),
      isCheck: _isCheck,
      isCheckmate: _isCheckmate,
      isStalemate: _isStalemate,
      moveHistory: _moveHistory,
    );
    _stateController.add(state);
  }

  @override
  Future<SaveData> save() async {
    return SaveData(
      gameId: 'chess',
      version: 1,
      savedAt: DateTime.now(),
      data: {
        'board': _board,
        'currentPlayer': _currentPlayer,
        'wins': _wins,
        'losses': _losses,
        'whiteCanCastleKingside': _whiteCanCastleKingside,
        'whiteCanCastleQueenside': _whiteCanCastleQueenside,
        'blackCanCastleKingside': _blackCanCastleKingside,
        'blackCanCastleQueenside': _blackCanCastleQueenside,
        'moveHistory': _moveHistory,
        'elapsedMs': _accumulatedTime.inMilliseconds,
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
    _whiteCanCastleKingside = json['whiteCanCastleKingside'] as bool;
    _whiteCanCastleQueenside = json['whiteCanCastleQueenside'] as bool;
    _blackCanCastleKingside = json['blackCanCastleKingside'] as bool;
    _blackCanCastleQueenside = json['blackCanCastleQueenside'] as bool;
    _moveHistory = json['moveHistory'] as String;
    _selectedPiece = null;
    _legalMoves = [];
    _isCheck = false;
    _isCheckmate = false;
    _isStalemate = false;
    _accumulatedTime = Duration(milliseconds: json['elapsedMs'] as int);
    _updateState(GameStatus.idle);
  }
}
