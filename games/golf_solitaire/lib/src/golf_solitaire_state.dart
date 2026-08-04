import 'package:game_engine/game_engine.dart';

class GolfSolitaireState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<List<int>> columns;
  final List<int> stock;
  final List<int> waste;
  final int? currentStockCard;
  final int stockIndex;
  final int removedCount;

  GolfSolitaireState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.columns,
    required this.stock,
    this.waste = const [],
    this.currentStockCard,
    this.stockIndex = 0,
    this.removedCount = 0,
  });

  GolfSolitaireState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<List<int>>? columns,
    List<int>? stock,
    List<int>? waste,
    int? currentStockCard,
    int? stockIndex,
    int? removedCount,
  }) {
    return GolfSolitaireState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      columns: columns ?? this.columns.map((c) => List<int>.from(c)).toList(),
      stock: stock ?? List.from(this.stock),
      waste: waste ?? List.from(this.waste),
      currentStockCard: currentStockCard ?? this.currentStockCard,
      stockIndex: stockIndex ?? this.stockIndex,
      removedCount: removedCount ?? this.removedCount,
    );
  }
}
