import 'package:game_engine/game_engine.dart';

class SudokuState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> puzzle;
  final List<List<int>> solution;
  final List<List<int?>> userGrid;
  final List<List<bool>> givenCells;
  final List<List<Set<int>>> notes;
  final bool pencilMode;
  final int? selectedRow;
  final int? selectedCol;
  final int errors;

  SudokuState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.puzzle,
    required this.solution,
    required this.userGrid,
    required this.givenCells,
    List<List<Set<int>>>? notes,
    this.pencilMode = false,
    this.selectedRow,
    this.selectedCol,
    this.errors = 0,
  }) : notes =
           notes ?? List.generate(9, (_) => List.generate(9, (_) => <int>{}));

  SudokuState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? puzzle,
    List<List<int>>? solution,
    List<List<int?>>? userGrid,
    List<List<bool>>? givenCells,
    List<List<Set<int>>>? notes,
    bool? pencilMode,
    int? selectedRow,
    int? selectedCol,
    int? errors,
  }) {
    return SudokuState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      puzzle: puzzle ?? this.puzzle,
      solution: solution ?? this.solution,
      userGrid: userGrid ?? this.userGrid,
      givenCells: givenCells ?? this.givenCells,
      notes: notes ?? this.notes,
      pencilMode: pencilMode ?? this.pencilMode,
      selectedRow: selectedRow ?? this.selectedRow,
      selectedCol: selectedCol ?? this.selectedCol,
      errors: errors ?? this.errors,
    );
  }
}
