import 'package:game_engine/game_engine.dart';

enum PileType { tableau, foundation, stock, waste }

class CardPile {
  final int id;
  final PileType type;
  final List<int> cards;
  final List<int> faceDown;
  int foundationSuit;

  CardPile({
    required this.id,
    required this.type,
    List<int>? cards,
    List<int>? faceDown,
    this.foundationSuit = -1,
  }) : cards = cards ?? [],
       faceDown = faceDown ?? [];

  CardPile copyWith({
    int? id,
    PileType? type,
    List<int>? cards,
    List<int>? faceDown,
    int? foundationSuit,
  }) {
    return CardPile(
      id: id ?? this.id,
      type: type ?? this.type,
      cards: cards ?? List.from(this.cards),
      faceDown: faceDown ?? List.from(this.faceDown),
      foundationSuit: foundationSuit ?? this.foundationSuit,
    );
  }

  int get faceUpCount => cards.length;

  List<int> get allFaceUp => List.from(cards);

  int? get topFaceUp => cards.isNotEmpty ? cards.last : null;

  int? get topFaceDown => faceDown.isNotEmpty ? faceDown.last : null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.index,
    'cards': cards,
    'faceDown': faceDown,
    'foundationSuit': foundationSuit,
  };

  factory CardPile.fromJson(Map<String, dynamic> json) => CardPile(
    id: json['id'] as int,
    type: PileType.values[json['type'] as int],
    cards: List<int>.from(json['cards'] as List),
    faceDown: List<int>.from(json['faceDown'] as List),
    foundationSuit: json['foundationSuit'] as int? ?? -1,
  );
}

class SolitaireState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<CardPile> tableau;
  final List<CardPile> foundations;
  final CardPile stock;
  final CardPile waste;
  final int? selectedPileId;
  final int? selectedCardIndex;
  final int moves;

  SolitaireState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.tableau,
    required this.foundations,
    required this.stock,
    required this.waste,
    this.selectedPileId,
    this.selectedCardIndex,
    this.moves = 0,
  });

  SolitaireState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<CardPile>? tableau,
    List<CardPile>? foundations,
    CardPile? stock,
    CardPile? waste,
    int? selectedPileId,
    int? selectedCardIndex,
    bool clearSelectedPileId = false,
    bool clearSelectedCardIndex = false,
    int? moves,
  }) {
    return SolitaireState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      tableau: tableau ?? this.tableau.map((p) => p.copyWith()).toList(),
      foundations:
          foundations ?? this.foundations.map((p) => p.copyWith()).toList(),
      stock: stock ?? this.stock.copyWith(),
      waste: waste ?? this.waste.copyWith(),
      selectedPileId: clearSelectedPileId
          ? null
          : (selectedPileId ?? this.selectedPileId),
      selectedCardIndex: clearSelectedCardIndex
          ? null
          : (selectedCardIndex ?? this.selectedCardIndex),
      moves: moves ?? this.moves,
    );
  }
}
