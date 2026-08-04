import 'package:game_engine/game_engine.dart';

class CheckersState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> board;
  final int currentPlayer;
  final (int, int)? selectedPiece;
  final bool mustJump;
  final int redCount;
  final int blackCount;

  CheckersState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.board,
    required this.currentPlayer,
    this.selectedPiece,
    required this.mustJump,
    required this.redCount,
    required this.blackCount,
  });

  CheckersState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? board,
    int? currentPlayer,
    (int, int)? selectedPiece,
    bool? mustJump,
    int? redCount,
    int? blackCount,
  }) {
    return CheckersState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      board: board ?? this.board,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      selectedPiece: selectedPiece ?? this.selectedPiece,
      mustJump: mustJump ?? this.mustJump,
      redCount: redCount ?? this.redCount,
      blackCount: blackCount ?? this.blackCount,
    );
  }
}
