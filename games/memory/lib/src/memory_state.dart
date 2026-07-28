import 'package:game_engine/game_engine.dart';

class MemoryCard {
  final int id;
  final int pairId;
  final String symbol;
  bool isFlipped;
  bool isMatched;

  MemoryCard({
    required this.id,
    required this.pairId,
    required this.symbol,
    this.isFlipped = false,
    this.isMatched = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'pairId': pairId,
    'symbol': symbol,
    'isFlipped': isFlipped,
    'isMatched': isMatched,
  };

  factory MemoryCard.fromJson(Map<String, dynamic> json) => MemoryCard(
    id: json['id'] as int,
    pairId: json['pairId'] as int,
    symbol: json['symbol'] as String,
    isFlipped: json['isFlipped'] as bool,
    isMatched: json['isMatched'] as bool,
  );
}

class MemoryState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<MemoryCard> cards;
  final int cols;
  final int rows;
  final int attempts;
  final int matchedPairs;
  final int totalPairs;

  const MemoryState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.cards,
    required this.cols,
    required this.rows,
    required this.attempts,
    required this.matchedPairs,
    required this.totalPairs,
  });

  MemoryState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<MemoryCard>? cards,
    int? cols,
    int? rows,
    int? attempts,
    int? matchedPairs,
    int? totalPairs,
  }) {
    return MemoryState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      cards: cards ?? this.cards,
      cols: cols ?? this.cols,
      rows: rows ?? this.rows,
      attempts: attempts ?? this.attempts,
      matchedPairs: matchedPairs ?? this.matchedPairs,
      totalPairs: totalPairs ?? this.totalPairs,
    );
  }
}
