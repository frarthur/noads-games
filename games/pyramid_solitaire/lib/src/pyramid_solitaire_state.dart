import 'package:game_engine/game_engine.dart';

class PyramidCard {
  final int card;
  final int row;
  final int col;
  bool removed;

  PyramidCard({
    required this.card,
    required this.row,
    required this.col,
    this.removed = false,
  });

  Map<String, dynamic> toJson() => {
    'card': card,
    'row': row,
    'col': col,
    'removed': removed,
  };

  factory PyramidCard.fromJson(Map<String, dynamic> json) => PyramidCard(
    card: json['card'] as int,
    row: json['row'] as int,
    col: json['col'] as int,
    removed: json['removed'] as bool,
  );
}

class PyramidSolitaireState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<PyramidCard> pyramid;
  final List<int> stock;
  final int? stockTop;
  final int stockIndex;
  final int? firstSelectedIndex;
  final bool stockSelected;

  PyramidSolitaireState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.pyramid,
    required this.stock,
    this.stockTop,
    this.stockIndex = 0,
    this.firstSelectedIndex,
    this.stockSelected = false,
  });

  PyramidSolitaireState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<PyramidCard>? pyramid,
    List<int>? stock,
    int? stockTop,
    int? stockIndex,
    int? firstSelectedIndex,
    int? secondSelectedIndex,
    bool clearFirstSelected = false,
    bool clearSecondSelected = false,
    bool clearStockTop = false,
  }) {
    return PyramidSolitaireState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      pyramid: pyramid ?? this.pyramid,
      stock: stock ?? List.from(this.stock),
      stockTop: clearStockTop ? null : (stockTop ?? this.stockTop),
      stockIndex: stockIndex ?? this.stockIndex,
      firstSelectedIndex: clearFirstSelected
          ? null
          : (firstSelectedIndex ?? this.firstSelectedIndex),
      stockSelected: stockSelected ?? this.stockSelected,
    );
  }
}
