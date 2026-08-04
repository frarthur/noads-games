import 'package:game_engine/game_engine.dart';

class HashiState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> values;
  final List<List<int>> horizontalBridges;
  final List<List<int>> verticalBridges;
  final int rows;
  final int cols;
  final int? selectedRow;
  final int? selectedCol;

  HashiState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.values,
    required this.horizontalBridges,
    required this.verticalBridges,
    required this.rows,
    required this.cols,
    this.selectedRow,
    this.selectedCol,
  });

  HashiState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? values,
    List<List<int>>? horizontalBridges,
    List<List<int>>? verticalBridges,
    int? selectedRow,
    int? selectedCol,
  }) {
    return HashiState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      values: values ?? this.values,
      horizontalBridges: horizontalBridges ?? this.horizontalBridges,
      verticalBridges: verticalBridges ?? this.verticalBridges,
      rows: rows,
      cols: cols,
      selectedRow: selectedRow ?? this.selectedRow,
      selectedCol: selectedCol ?? this.selectedCol,
    );
  }
}
