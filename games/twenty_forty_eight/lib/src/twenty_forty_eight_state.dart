import 'package:game_engine/game_engine.dart';

class TwentyFortyEightState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> grid;
  final int size;

  const TwentyFortyEightState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.grid,
    required this.size,
  });

  TwentyFortyEightState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? grid,
    int? size,
  }) {
    return TwentyFortyEightState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      grid: grid ?? this.grid,
      size: size ?? this.size,
    );
  }

  Map<String, dynamic> toJson() => {
    'score': score,
    'elapsedMs': elapsedTime.inMilliseconds,
    'grid': grid,
    'size': size,
  };

  factory TwentyFortyEightState.fromJson(Map<String, dynamic> json) =>
      TwentyFortyEightState(
        status: GameStatus.idle,
        score: json['score'] as int,
        elapsedTime: Duration(milliseconds: json['elapsedMs'] as int),
        grid: (json['grid'] as List)
            .map((r) => (r as List).cast<int>())
            .toList(),
        size: json['size'] as int,
      );
}
