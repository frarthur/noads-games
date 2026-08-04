import 'package:game_engine/game_engine.dart';

class TicTacToeState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<int> board;
  final int currentPlayer;
  final bool isDraw;
  final bool playerStartsNext;

  TicTacToeState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.board,
    required this.currentPlayer,
    this.isDraw = false,
    this.playerStartsNext = true,
  });

  TicTacToeState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<int>? board,
    int? currentPlayer,
    bool? isDraw,
    bool? playerStartsNext,
  }) {
    return TicTacToeState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      board: board ?? this.board,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      isDraw: isDraw ?? this.isDraw,
      playerStartsNext: playerStartsNext ?? this.playerStartsNext,
    );
  }
}
