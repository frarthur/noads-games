import 'package:game_engine/game_engine.dart';

class DominoesState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<(int, int)> playerHand;
  final List<(int, int)> aiHand;
  final List<(int, int)> boardTiles;
  final int leftEnd;
  final int rightEnd;
  final int boneyardCount;
  final int currentPlayer;
  final int playerCount;
  final int aiCount;

  DominoesState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.playerHand,
    required this.aiHand,
    required this.boardTiles,
    required this.leftEnd,
    required this.rightEnd,
    required this.boneyardCount,
    required this.currentPlayer,
    required this.playerCount,
    required this.aiCount,
  });

  DominoesState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<(int, int)>? playerHand,
    List<(int, int)>? aiHand,
    List<(int, int)>? boardTiles,
    int? leftEnd,
    int? rightEnd,
    int? boneyardCount,
    int? currentPlayer,
    int? playerCount,
    int? aiCount,
  }) {
    return DominoesState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      playerHand: playerHand ?? this.playerHand,
      aiHand: aiHand ?? this.aiHand,
      boardTiles: boardTiles ?? this.boardTiles,
      leftEnd: leftEnd ?? this.leftEnd,
      rightEnd: rightEnd ?? this.rightEnd,
      boneyardCount: boneyardCount ?? this.boneyardCount,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      playerCount: playerCount ?? this.playerCount,
      aiCount: aiCount ?? this.aiCount,
    );
  }
}
