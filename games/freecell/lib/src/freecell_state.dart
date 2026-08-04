import 'package:game_engine/game_engine.dart';

class FreeCellState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> tableau;
  final List<int?> freeCells;
  final List<List<int>> foundations;
  final int? selectedSourceType;
  final int? selectedSourceIndex;
  final int? selectedCardIndex;
  final int moves;

  FreeCellState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.tableau,
    required this.freeCells,
    required this.foundations,
    this.selectedSourceType,
    this.selectedSourceIndex,
    this.selectedCardIndex,
    this.moves = 0,
  });

  FreeCellState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? tableau,
    List<int?>? freeCells,
    List<List<int>>? foundations,
    int? selectedSourceType,
    int? selectedSourceIndex,
    int? selectedCardIndex,
    bool clearSelection = false,
    int? moves,
  }) {
    return FreeCellState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      tableau: tableau ?? this.tableau.map((c) => List<int>.from(c)).toList(),
      freeCells: freeCells ?? List<int?>.from(this.freeCells),
      foundations:
          foundations ??
          this.foundations.map((f) => List<int>.from(f)).toList(),
      selectedSourceType: clearSelection
          ? null
          : (selectedSourceType ?? this.selectedSourceType),
      selectedSourceIndex: clearSelection
          ? null
          : (selectedSourceIndex ?? this.selectedSourceIndex),
      selectedCardIndex: clearSelection
          ? null
          : (selectedCardIndex ?? this.selectedCardIndex),
      moves: moves ?? this.moves,
    );
  }
}
