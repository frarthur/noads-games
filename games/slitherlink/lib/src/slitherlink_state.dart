import 'package:game_engine/game_engine.dart';

class SlitherlinkState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<bool>> horizontalEdges;
  final List<List<bool>> verticalEdges;
  final List<List<int>> clues;
  final int size;

  SlitherlinkState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.horizontalEdges,
    required this.verticalEdges,
    required this.clues,
    required this.size,
  });

  SlitherlinkState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<bool>>? horizontalEdges,
    List<List<bool>>? verticalEdges,
    List<List<int>>? clues,
  }) {
    return SlitherlinkState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      horizontalEdges: horizontalEdges ?? this.horizontalEdges,
      verticalEdges: verticalEdges ?? this.verticalEdges,
      clues: clues ?? this.clues,
      size: size,
    );
  }
}
