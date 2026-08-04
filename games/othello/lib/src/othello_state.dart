import 'package:game_engine/game_engine.dart';

class OthelloState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> board;
  final int currentPlayer;
  final List<(int, int)> validMoves;
  final int blackCount;
  final int whiteCount;
  final int boardSize;

  OthelloState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.board,
    required this.currentPlayer,
    required this.validMoves,
    required this.blackCount,
    required this.whiteCount,
    required this.boardSize,
  });

  OthelloState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? board,
    int? currentPlayer,
    List<(int, int)>? validMoves,
    int? blackCount,
    int? whiteCount,
    int? boardSize,
  }) {
    return OthelloState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      board: board ?? this.board,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      validMoves: validMoves ?? this.validMoves,
      blackCount: blackCount ?? this.blackCount,
      whiteCount: whiteCount ?? this.whiteCount,
      boardSize: boardSize ?? this.boardSize,
    );
  }
}
