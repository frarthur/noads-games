import 'package:game_engine/game_engine.dart';

class NumberlinkState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> puzzle;
  final List<List<int>> userGrid;
  final int selectedPair;
  final int size;
  final int pairs;

  NumberlinkState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.puzzle,
    required this.userGrid,
    this.selectedPair = 0,
    required this.size,
    required this.pairs,
  });

  NumberlinkState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? puzzle,
    List<List<int>>? userGrid,
    int? selectedPair,
  }) {
    return NumberlinkState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      puzzle: puzzle ?? this.puzzle,
      userGrid: userGrid ?? this.userGrid,
      selectedPair: selectedPair ?? this.selectedPair,
      size: size,
      pairs: pairs,
    );
  }
}
