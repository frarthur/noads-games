import 'package:game_engine/game_engine.dart';

class FutoshikiState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> solution;
  final List<List<int?>> puzzle;
  final List<List<bool>> givenCells;
  final List<List<String?>> horizontalInequalities;
  final List<List<String?>> verticalInequalities;
  final List<List<int?>> userGrid;
  final int? selectedRow;
  final int? selectedCol;
  final int size;

  FutoshikiState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.solution,
    required this.puzzle,
    required this.givenCells,
    required this.horizontalInequalities,
    required this.verticalInequalities,
    required this.userGrid,
    this.selectedRow,
    this.selectedCol,
    required this.size,
  });

  FutoshikiState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? solution,
    List<List<int?>>? puzzle,
    List<List<bool>>? givenCells,
    List<List<String?>>? horizontalInequalities,
    List<List<String?>>? verticalInequalities,
    List<List<int?>>? userGrid,
    int? selectedRow,
    int? selectedCol,
    int? size,
  }) {
    return FutoshikiState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      solution: solution ?? this.solution,
      puzzle: puzzle ?? this.puzzle,
      givenCells: givenCells ?? this.givenCells,
      horizontalInequalities:
          horizontalInequalities ?? this.horizontalInequalities,
      verticalInequalities: verticalInequalities ?? this.verticalInequalities,
      userGrid: userGrid ?? this.userGrid,
      selectedRow: selectedRow ?? this.selectedRow,
      selectedCol: selectedCol ?? this.selectedCol,
      size: size ?? this.size,
    );
  }
}
