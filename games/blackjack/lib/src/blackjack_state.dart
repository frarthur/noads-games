import 'package:game_engine/game_engine.dart';

enum BlackjackPhase { betting, playerTurn, dealerTurn, roundOver }

class BlackjackCard {
  final String suit;
  final String rank;
  final int value;

  const BlackjackCard({
    required this.suit,
    required this.rank,
    required this.value,
  });

  String get display => '$rank$suit';

  Map<String, dynamic> toJson() => {'suit': suit, 'rank': rank, 'value': value};

  factory BlackjackCard.fromJson(Map<String, dynamic> json) => BlackjackCard(
    suit: json['suit'] as String,
    rank: json['rank'] as String,
    value: json['value'] as int,
  );
}

class BlackjackState extends GameState {
  @override
  final GameStatus status;
  @override
  final int score;
  @override
  Duration elapsedTime;
  final List<BlackjackCard> playerHand;
  final List<BlackjackCard> dealerHand;
  final int bet;
  final int balance;
  final BlackjackPhase phase;
  final bool dealerSecondCardHidden;
  final String? resultMessage;

  BlackjackState({
    required this.status,
    required this.score,
    required this.elapsedTime,
    required this.playerHand,
    required this.dealerHand,
    required this.bet,
    required this.balance,
    required this.phase,
    required this.dealerSecondCardHidden,
    this.resultMessage,
  });

  int get playerScore => handScore(playerHand);
  int get dealerScore => dealerVisibleScore(dealerHand, dealerSecondCardHidden);

  static int handScore(List<BlackjackCard> hand) {
    var score = 0;
    var aces = 0;
    for (final card in hand) {
      score += card.value;
      if (card.rank == 'A') aces++;
    }
    while (score > 21 && aces > 0) {
      score -= 10;
      aces--;
    }
    return score;
  }

  static int dealerVisibleScore(List<BlackjackCard> hand, bool hideSecond) {
    final visible = hideSecond && hand.length > 1 ? [hand.first] : hand;
    return handScore(visible);
  }

  BlackjackState copyWith({
    GameStatus? status,
    int? score,
    Duration? elapsedTime,
    List<BlackjackCard>? playerHand,
    List<BlackjackCard>? dealerHand,
    int? bet,
    int? balance,
    BlackjackPhase? phase,
    bool? dealerSecondCardHidden,
    String? resultMessage,
    bool clearResult = false,
  }) {
    return BlackjackState(
      status: status ?? this.status,
      score: score ?? this.score,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      playerHand: playerHand ?? this.playerHand,
      dealerHand: dealerHand ?? this.dealerHand,
      bet: bet ?? this.bet,
      balance: balance ?? this.balance,
      phase: phase ?? this.phase,
      dealerSecondCardHidden:
          dealerSecondCardHidden ?? this.dealerSecondCardHidden,
      resultMessage: clearResult ? null : (resultMessage ?? this.resultMessage),
    );
  }
}
