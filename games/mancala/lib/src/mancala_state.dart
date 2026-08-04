import 'package:game_engine/game_engine.dart';

class MancalaState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<int> pits;
  final int storePlayer;
  final int storeAi;
  final int currentPlayer;

  MancalaState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.pits,
    required this.storePlayer,
    required this.storeAi,
    required this.currentPlayer,
  });

  MancalaState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<int>? pits,
    int? storePlayer,
    int? storeAi,
    int? currentPlayer,
  }) {
    return MancalaState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      pits: pits ?? this.pits,
      storePlayer: storePlayer ?? this.storePlayer,
      storeAi: storeAi ?? this.storeAi,
      currentPlayer: currentPlayer ?? this.currentPlayer,
    );
  }
}
