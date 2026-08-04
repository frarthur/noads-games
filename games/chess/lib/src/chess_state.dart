import 'package:game_engine/game_engine.dart';

class ChessState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> board;
  final int currentPlayer;
  final (int, int)? selectedPiece;
  final List<(int, int)> legalMoves;
  final bool isCheck;
  final bool isCheckmate;
  final bool isStalemate;
  final String moveHistory;

  ChessState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.board,
    required this.currentPlayer,
    this.selectedPiece,
    required this.legalMoves,
    required this.isCheck,
    required this.isCheckmate,
    required this.isStalemate,
    required this.moveHistory,
  });

  ChessState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? board,
    int? currentPlayer,
    (int, int)? selectedPiece,
    List<(int, int)>? legalMoves,
    bool? isCheck,
    bool? isCheckmate,
    bool? isStalemate,
    String? moveHistory,
  }) {
    return ChessState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      board: board ?? this.board,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      selectedPiece: selectedPiece ?? this.selectedPiece,
      legalMoves: legalMoves ?? this.legalMoves,
      isCheck: isCheck ?? this.isCheck,
      isCheckmate: isCheckmate ?? this.isCheckmate,
      isStalemate: isStalemate ?? this.isStalemate,
      moveHistory: moveHistory ?? this.moveHistory,
    );
  }
}
