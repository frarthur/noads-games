import 'package:game_engine/game_engine.dart';

enum KakuroCellType { block, clue, input }

class KakuroCell {
  final KakuroCellType type;
  final int rowSum;
  final int colSum;
  final int value;
  final bool given;

  const KakuroCell({
    this.type = KakuroCellType.input,
    this.rowSum = 0,
    this.colSum = 0,
    this.value = 0,
    this.given = false,
  });
}

class KakuroState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<KakuroCell>> cells;
  final int rows;
  final int cols;

  KakuroState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.cells,
    required this.rows,
    required this.cols,
  });

  KakuroState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<KakuroCell>>? cells,
  }) {
    return KakuroState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      cells: cells ?? this.cells,
      rows: rows,
      cols: cols,
    );
  }
}
