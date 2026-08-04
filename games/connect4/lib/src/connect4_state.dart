import 'package:game_engine/game_engine.dart';

class Connect4State extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> board;
  final int currentPlayer;
  final int lastCol;
  final int lastRow;

  Connect4State({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.board,
    required this.currentPlayer,
    this.lastCol = -1,
    this.lastRow = -1,
  });

  Connect4State copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? board,
    int? currentPlayer,
    int? lastCol,
    int? lastRow,
  }) {
    return Connect4State(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      board: board ?? this.board,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      lastCol: lastCol ?? this.lastCol,
      lastRow: lastRow ?? this.lastRow,
    );
  }
}
