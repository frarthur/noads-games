import 'package:game_engine/game_engine.dart';

class HitoriState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> puzzle;
  final List<List<bool>> shaded;
  final int size;

  HitoriState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.puzzle,
    required this.shaded,
    required this.size,
  });

  HitoriState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? puzzle,
    List<List<bool>>? shaded,
  }) {
    return HitoriState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      puzzle: puzzle ?? this.puzzle,
      shaded: shaded ?? this.shaded,
      size: size,
    );
  }
}
