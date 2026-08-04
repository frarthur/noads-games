import 'package:game_engine/game_engine.dart';

class NonogramState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> solution;
  final List<List<int>> userGrid;
  final List<List<int>> rowClues;
  final List<List<int>> colClues;
  final List<List<bool>> givenCells;
  final int size;

  NonogramState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.solution,
    required this.userGrid,
    required this.rowClues,
    required this.colClues,
    required this.givenCells,
    required this.size,
  });

  NonogramState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? solution,
    List<List<int>>? userGrid,
    List<List<int>>? rowClues,
    List<List<int>>? colClues,
    List<List<bool>>? givenCells,
    int? size,
  }) {
    return NonogramState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      solution: solution ?? this.solution,
      userGrid: userGrid ?? this.userGrid,
      rowClues: rowClues ?? this.rowClues,
      colClues: colClues ?? this.colClues,
      givenCells: givenCells ?? this.givenCells,
      size: size ?? this.size,
    );
  }
}
