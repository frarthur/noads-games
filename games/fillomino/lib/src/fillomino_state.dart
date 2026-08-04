import 'package:game_engine/game_engine.dart';

class FillominoState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int?>> puzzle;
  final List<List<int>> solution;
  final List<List<int?>> userGrid;
  final List<List<bool>> givenCells;
  final int? selectedRow;
  final int? selectedCol;
  final int size;

  FillominoState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.puzzle,
    required this.solution,
    required this.userGrid,
    required this.givenCells,
    this.selectedRow,
    this.selectedCol,
    required this.size,
  });

  FillominoState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int?>>? puzzle,
    List<List<int>>? solution,
    List<List<int?>>? userGrid,
    List<List<bool>>? givenCells,
    int? selectedRow,
    int? selectedCol,
    int? size,
  }) {
    return FillominoState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      puzzle: puzzle ?? this.puzzle,
      solution: solution ?? this.solution,
      userGrid: userGrid ?? this.userGrid,
      givenCells: givenCells ?? this.givenCells,
      selectedRow: selectedRow ?? this.selectedRow,
      selectedCol: selectedCol ?? this.selectedCol,
      size: size ?? this.size,
    );
  }
}
