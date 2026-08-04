import 'package:game_engine/game_engine.dart';

class SkyscrapersState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> solution;
  final List<List<int?>> puzzle;
  final List<List<bool>> givenCells;
  final List<int> topClues;
  final List<int> bottomClues;
  final List<int> leftClues;
  final List<int> rightClues;
  final List<List<int?>> userGrid;
  final int? selectedRow;
  final int? selectedCol;
  final int size;

  SkyscrapersState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.solution,
    required this.puzzle,
    required this.givenCells,
    required this.topClues,
    required this.bottomClues,
    required this.leftClues,
    required this.rightClues,
    required this.userGrid,
    this.selectedRow,
    this.selectedCol,
    required this.size,
  });
}
